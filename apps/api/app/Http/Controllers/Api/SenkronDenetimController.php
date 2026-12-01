<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Support\Sync\SenkronDenetimi;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/**
 * İki yönlü denetimin okuma uçları (2026-12-01, API 1.33.0). Gerekçe ve sözleşme
 * `SenkronDenetimi` başlığında. Üçü de YALNIZ OKUR ve oturumdaki bayiyle sınırlıdır (RLS +
 * açık `tenant_id` koşulu); yazma yine yalnız `sync/push` üzerinden olur.
 */
class SenkronDenetimController extends Controller
{
    /** GET /api/v1/sync/denetim — tip → kova → [sayı, özet]. */
    public function ozet(Request $request, SenkronDenetimi $denetim): JsonResponse
    {
        return response()->json(['tipler' => $denetim->ozet($this->bayi($request))]);
    }

    /** GET /api/v1/sync/denetim/kova?tip=&kova= — kovanın [id, damga, silindi] listesi. */
    public function kova(Request $request, SenkronDenetimi $denetim): JsonResponse
    {
        $v = $request->validate([
            'tip' => ['required', 'string', Rule::in(array_keys(SenkronDenetimi::TIPLER))],
            'kova' => ['required', 'string', 'regex:/^[0-9a-f]$/'],
        ]);

        return response()->json([
            'satirlar' => $denetim->kova($this->bayi($request), (string) $v['tip'], (string) $v['kova']),
        ]);
    }

    /** POST /api/v1/sync/denetim/satirlar {tip, ids[]} — satırların tam hâli. */
    public function satirlar(Request $request, SenkronDenetimi $denetim): JsonResponse
    {
        $v = $request->validate([
            'tip' => ['required', 'string', Rule::in(array_keys(SenkronDenetimi::TIPLER))],
            'ids' => ['required', 'array', 'min:1', 'max:'.SenkronDenetimi::SATIR_TAVANI],
            'ids.*' => ['required', 'uuid'],
        ]);
        /** @var list<string> $kimlikler */
        $kimlikler = array_values(array_map('strval', (array) $v['ids']));

        return response()->json(['satirlar' => $denetim->satirlar((string) $v['tip'], $kimlikler)]);
    }

    private function bayi(Request $request): string
    {
        /** @var User $user */
        $user = $request->user();

        return (string) $user->tenant_id;
    }
}
