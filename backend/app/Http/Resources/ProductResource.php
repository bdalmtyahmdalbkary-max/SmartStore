<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\Product */
class ProductResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $imagePath = $this->image_path ?: config('smartstore.default_product_image');

        return [
            'id' => $this->id,
            'name' => $this->name,
            'slug' => $this->slug,
            'brand' => $this->brand,
            'description' => $this->description,
            'price' => (float) $this->price,
            'old_price' => $this->old_price !== null ? (float) $this->old_price : null,
            'discount_percent' => (int) $this->discount_percent,
            'rating' => (float) $this->rating,
            'reviews_count' => (int) $this->reviews_count,
            'stock' => (int) $this->stock,
            'in_stock' => $this->stock > 0,
            'image_url' => url($imagePath),
            'gallery' => collect($this->gallery ?? [])
                ->map(fn (string $path) => url($path))
                ->values()
                ->all(),
            'is_featured' => (bool) $this->is_featured,
            'is_favorite' => (bool) ($this->is_favorite ?? false),
            'category' => [
                'id' => $this->category?->id,
                'name' => $this->category?->name,
                'slug' => $this->category?->slug,
            ],
        ];
    }
}