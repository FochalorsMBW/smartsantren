<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\ActivityRead;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ActivityController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $type = $request->query('type');
        $unreadOnly = $request->boolean('unread');

        $query = $this->visibleActivities($request)->latest();
        if ($type && $type !== 'all') {
            $query->where('type', $type);
        }
        if ($unreadOnly) {
            $query->whereDoesntHave('reads', fn ($q) => $q->where('user_id', $request->user()->id));
        }

        $items = $query->limit(min((int) $request->query('limit', 50), 100))->get();

        return response()->json([
            'items' => $items->map(fn (ActivityLog $item) => [
                'id' => $item->id,
                'type' => $item->type,
                'title' => $item->title,
                'body' => $item->body,
                'timestamp' => $item->created_at?->toISOString(),
                'is_read' => ActivityRead::where('activity_log_id', $item->id)
                    ->where('user_id', $request->user()->id)
                    ->exists(),
            ])->values(),
        ]);
    }

    public function read(Request $request, string $activity): JsonResponse
    {
        $activity = ActivityLog::findOrFail($activity);
        abort_unless(
            $this->visibleActivities($request)->whereKey($activity->id)->exists(),
            404
        );
        ActivityRead::firstOrCreate(
            ['activity_log_id' => $activity->id, 'user_id' => $request->user()->id],
            ['read_at' => now()]
        );

        return response()->json(['message' => 'Aktivitas ditandai dibaca.']);
    }

    public function readAll(Request $request): JsonResponse
    {
        $this->visibleActivities($request)->select('id')->chunkById(100, function ($items) use ($request) {
            foreach ($items as $item) {
                ActivityRead::firstOrCreate(
                    ['activity_log_id' => $item->id, 'user_id' => $request->user()->id],
                    ['read_at' => now()]
                );
            }
        });

        return response()->json(['message' => 'Semua aktivitas ditandai dibaca.']);
    }

    private function visibleActivities(Request $request)
    {
        return ActivityLog::query()->when(
            $request->user()->role === 'mentor',
            fn ($query) => $query->where('actor_id', $request->user()->id)
        );
    }
}
