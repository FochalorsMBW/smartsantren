<?php

namespace App\Http\Resources;

class ApprovalResource extends TransformerResource
{
    public function resolve(): array
    {
        $approval = $this->resource;

        return [
            'id' => $approval->id,
            'type' => $approval->type,
            'status' => $approval->status,
            'santri_id' => $approval->santri_id,
            'santri_name' => $approval->santri_name,
            'requested_by_id' => $approval->requested_by_id,
            'requested_by_role' => $approval->requested_by_role,
            'from_mentor_id' => $approval->from_mentor_id,
            'to_mentor_id' => $approval->to_mentor_id,
            'target_surah_name' => $approval->target_surah_name,
            'payload' => $approval->payload ?? [],
            'reason' => $approval->reason,
            'decided_by_id' => $approval->decided_by_id,
            'decided_at' => $approval->decided_at?->toISOString(),
            'decision_note' => $approval->decision_note,
            'created_at' => $approval->created_at?->toISOString(),
        ];
    }
}
