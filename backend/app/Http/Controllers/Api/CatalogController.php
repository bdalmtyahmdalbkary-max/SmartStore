<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\CategoryResource;
use App\Http\Resources\ProductResource;
use App\Models\Category;
use App\Models\Product;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CatalogController extends Controller
{
    /**
     * GET /api/home
     *
     * كل البيانات القادمة من MySQL عبر Laravel (لا بيانات ثابتة في Flutter).
     */
    public function home(Request $request): JsonResponse
    {
        $favoriteIds = $this->favoriteIds($request);

        $featured = Product::query()
            ->active()
            ->with('category')
            ->where('is_featured', true)
            ->orderByDesc('rating')
            ->limit(8)
            ->get();

        $latest = Product::query()
            ->active()
            ->with('category')
            ->latest('id')
            ->limit(8)
            ->get();

        $deals = Product::query()
            ->active()
            ->with('category')
            ->where('discount_percent', '>', 0)
            ->orderByDesc('discount_percent')
            ->limit(6)
            ->get();

        $categories = Category::query()
            ->withCount(['products' => fn ($query) => $query->where('is_active', true)])
            ->orderBy('sort_order')
            ->get();

        return ApiResponse::success('Home feed retrieved.', [
            'categories' => CategoryResource::collection($categories)->resolve(),
            'featured' => $this->decorate($featured, $favoriteIds),
            'latest' => $this->decorate($latest, $favoriteIds),
            'deals' => $this->decorate($deals, $favoriteIds),
        ]);
    }

    /**
     * GET /api/products?search=&category=&sort=&page=
     */
    public function products(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'search' => ['nullable', 'string', 'max:100'],
            'category' => ['nullable', 'string', 'max:100'],
            'sort' => ['nullable', 'in:latest,price_asc,price_desc,rating'],
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:50'],
        ]);

        $query = Product::query()->active()->with('category')->search($validated['search'] ?? null);

        if (! empty($validated['category'])) {
            $query->whereHas('category', fn ($inner) => $inner->where('slug', $validated['category']));
        }

        match ($validated['sort'] ?? 'latest') {
            'price_asc' => $query->orderBy('price'),
            'price_desc' => $query->orderByDesc('price'),
            'rating' => $query->orderByDesc('rating'),
            default => $query->latest('id'),
        };

        $products = $query->paginate($validated['per_page'] ?? 10);

        return ApiResponse::success('Products retrieved.', [
            'items' => $this->decorate($products->getCollection(), $this->favoriteIds($request)),
            'meta' => [
                'current_page' => $products->currentPage(),
                'last_page' => $products->lastPage(),
                'per_page' => $products->perPage(),
                'total' => $products->total(),
            ],
        ]);
    }

    /**
     * GET /api/products/{product}
     */
    public function show(Request $request, Product $product): JsonResponse
    {
        abort_unless($product->is_active, 404, 'Product not found.');

        $product->load('category');

        $favoriteIds = $this->favoriteIds($request);

        $related = Product::query()
            ->active()
            ->with('category')
            ->where('category_id', $product->category_id)
            ->whereKeyNot($product->id)
            ->limit(6)
            ->get();

        return ApiResponse::success('Product retrieved.', [
            'product' => $this->present($product, $favoriteIds),
            'related' => $this->decorate($related, $favoriteIds),
        ]);
    }

    /**
     * GET /api/categories
     */
    public function categories(): JsonResponse
    {
        $categories = Category::query()
            ->withCount(['products' => fn ($query) => $query->where('is_active', true)])
            ->orderBy('sort_order')
            ->get();

        return ApiResponse::success('Categories retrieved.', CategoryResource::collection($categories)->resolve());
    }

    private function favoriteIds(Request $request): array
    {
        if (! $request->user('sanctum')) {
            return [];
        }

        return $request->user('sanctum')
            ->favorites()
            ->pluck('product_id')
            ->all();
    }

    /**
     * @param  \Illuminate\Support\Collection<int, Product>  $products
     */
    private function decorate($products, array $favoriteIds): array
    {
        return $products
            ->map(fn (Product $product) => $this->present($product, $favoriteIds))
            ->all();
    }

    /**
     * يحوّل المنتج إلى مصفوفة مع علم المفضلة المحسوب لهذا المستخدم.
     * يُضاف كـ attribute مؤقت (غير مخزَّن في قاعدة البيانات).
     */
    private function present(Product $product, array $favoriteIds): array
    {
        $product->setAttribute('is_favorite', in_array($product->id, $favoriteIds, true));

        return (new ProductResource($product))->resolve();
    }
}