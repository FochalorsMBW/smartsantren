<?php

namespace App\Http\Resources;

use Illuminate\Support\Collection;

abstract class TransformerResource
{
    public function __construct(protected readonly mixed $resource)
    {
    }

    public static function make(mixed $resource): static
    {
        return new static($resource);
    }

    public static function collection(iterable $resources): Collection
    {
        return collect($resources)->map(
            fn ($resource) => static::make($resource)->resolve()
        );
    }

    abstract public function resolve(): array;
}
