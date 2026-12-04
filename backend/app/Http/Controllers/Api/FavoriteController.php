<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ProductResource;
use App\Models\Favorite;
use App\Models\Product;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class FavoriteController extends Controller
{
    /**
     * GET /api/favorites
     */
    public function index(Request $request): JsonResponse
    {
        $favorites = $request->user()
            ->favoriteProducts()
            ->with('category')
            ->latest('favorites.created_at')
            ->get();

        $items = $favorites->map(function (Product $product) {
            $product->setAttribute('is_favorite', true);

            return (new ProductResource($product))->resolve();
        })->all();

        return ApiResponse::success('Favorites retrieved.', $items);
    }

    /**
     * POST /api/favorites/toggle
     */
    public function toggle(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'product_id' => ['required', 'integer', 'exists:products,id'],
        ]);

        $user = $request->user();
        $productId = $validated['product_id'];

        $existing = Favorite::query()
            ->where('user_id', $user->id)
            ->where('product_id', $productId)
            ->first();

        if ($existing) {
            $existing->delete();

            return ApiResponse::success('Removed from favorites.', [
                'product_id' => $productId,
                'is_favorite' => false,
            ]);
        }

        Favorite::create([
            'user_id' => $user->id,
            'product_id' => $productId,
        ]);

        return ApiResponse::success('Added to favorites.', [
            'product_id' => $productId,
            'is_favorite' => true,
        ]);
    }
}