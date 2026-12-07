<?php

namespace App\Install;

/**
 * The .env file as lines: values are replaced where their key stands (comments and order stay)
 * or added at the end, and the file is written in one step (a temporary file renamed over it).
 */
final class EnvFile
{
    /** @var list<string> */
    private array $lines;

    private function __construct(private string $path, array $lines)
    {
        $this->lines = $lines;
    }

    /** The file at $path, or a copy of $template when it does not exist yet. */
    public static function load(string $path, ?string $template = null): self
    {
        $source = is_file($path) ? $path : ($template !== null && is_file($template) ? $template : null);
        $text = $source !== null ? (string) file_get_contents($source) : '';

        return new self($path, $text === '' ? [] : preg_split('/\r\n|\n|\r/', rtrim($text, "\r\n")));
    }

    public function get(string $key): ?string
    {
        foreach ($this->lines as $line) {
            if (preg_match('/^\s*' . preg_quote($key, '/') . '\s*=(.*)$/', $line, $m)) {
                return self::unquote(trim($m[1]));
            }
        }

        return null;
    }

    public function set(string $key, string|int|bool|null $value): self
    {
        if (!preg_match('/^[A-Z][A-Z0-9_]*$/', $key)) {
            throw new \InvalidArgumentException("Bad .env key: $key");
        }
        $line = $key . '=' . self::quote($value);
        foreach ($this->lines as $i => $existing) {
            if (preg_match('/^\s*' . preg_quote($key, '/') . '\s*=/', $existing)) {
                $this->lines[$i] = $line;

                return $this;
            }
        }
        $this->lines[] = $line;

        return $this;
    }

    /** @param array<string, string|int|bool|null> $values */
    public function setMany(array $values): self
    {
        foreach ($values as $key => $value) {
            $this->set($key, $value);
        }

        return $this;
    }

    public function save(): void
    {
        $tmp = $this->path . '.tmp-' . bin2hex(random_bytes(4));
        // LF everywhere: the file is the same on the Linux server and in a Windows checkout
        if (file_put_contents($tmp, implode("\n", $this->lines) . "\n") === false) {
            throw new \RuntimeException('The .env file could not be written.');
        }
        @chmod($tmp, 0600);
        if (!@rename($tmp, $this->path)) {
            @unlink($tmp);
            throw new \RuntimeException('The .env file could not be replaced.');
        }
    }

    /**
     * A value as phpdotenv reads it back: plain when it is a simple word, otherwise in double
     * quotes with \ " and $ escaped (so nothing is read as a ${VARIABLE}).
     */
    public static function quote(string|int|bool|null $value): string
    {
        if ($value === null) {
            return '';
        }
        if (is_bool($value)) {
            return $value ? 'true' : 'false';
        }
        $value = (string) $value;
        if (preg_match('/[\r\n\0]/', $value)) {
            throw new \InvalidArgumentException('A .env value cannot hold a line break.');
        }
        if ($value === '' || preg_match('/^[A-Za-z0-9_.:\/@+,=-]+$/', $value)) {
            return $value;
        }

        return '"' . str_replace(['\\', '"', '$'], ['\\\\', '\\"', '\\$'], $value) . '"';
    }

    private static function unquote(string $raw): string
    {
        if (strlen($raw) >= 2 && $raw[0] === '"' && str_ends_with($raw, '"')) {
            // phpdotenv's escapes: \" \\ \$ (a backslash before anything else stays)
            $inner = substr($raw, 1, -1);
            $out = '';
            for ($i = 0, $n = strlen($inner); $i < $n; $i++) {
                if ($inner[$i] === '\\' && $i + 1 < $n && in_array($inner[$i + 1], ['"', '\\', '$'], true)) {
                    $out .= $inner[++$i];
                } else {
                    $out .= $inner[$i];
                }
            }

            return $out;
        }
        if (strlen($raw) >= 2 && $raw[0] === "'" && str_ends_with($raw, "'")) {
            return substr($raw, 1, -1);
        }

        return preg_replace('/\s+#.*$/', '', $raw);
    }
}
