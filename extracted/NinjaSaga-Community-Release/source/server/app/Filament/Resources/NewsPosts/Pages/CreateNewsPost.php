<?php

namespace App\Filament\Resources\NewsPosts\Pages;

use App\Filament\Resources\NewsPosts\NewsPostResource;
use App\Models\NewsPost;
use Filament\Resources\Pages\CreateRecord;
use Illuminate\Database\Eloquent\Model;

class CreateNewsPost extends CreateRecord
{
    protected static string $resource = NewsPostResource::class;

    protected function handleRecordCreation(array $data): Model
    {
        $post = new NewsPost($data);
        $post->author_id = auth()->id(); // not fillable: always the signed-in staff member
        $post->save();

        return $post;
    }
}
