<?php
// Lists `use App\...` imports (in server/app, routes, tests) whose class file does not exist.
//   php tools/check-imports.php
$root = dirname(__DIR__) . '/server';
$missing = [];
foreach (['app', 'routes', 'tests', 'database'] as $dir) {
    $it = new RecursiveIteratorIterator(new RecursiveDirectoryIterator("$root/$dir", FilesystemIterator::SKIP_DOTS));
    foreach ($it as $file) {
        if (substr($file, -4) !== '.php') {
            continue;
        }
        preg_match_all('/^use (App\\\\[A-Za-z0-9_\\\\]+)(?: as \w+)?;/m', file_get_contents((string) $file), $m);
        foreach ($m[1] as $class) {
            $path = "$root/app/" . str_replace('\\', '/', substr($class, 4)) . '.php';
            if (!is_file($path)) {
                $missing[] = str_replace($root . DIRECTORY_SEPARATOR, '', (string) $file) . ' -> ' . $class;
            }
        }
    }
}
echo $missing ? implode("\n", $missing) . "\n" : "no missing imports\n";
exit($missing ? 1 : 0);
