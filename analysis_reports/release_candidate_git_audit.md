# SmartSantren V1 Release Candidate Git Audit

Tanggal: 12 Juni 2026

Tujuan: mencatat kondisi worktree sebelum commit release candidate.

## Kesimpulan

Commit otomatis seluruh worktree tidak direkomendasikan tanpa review staging, karena perubahan sangat besar dan mencakup:

- source code fitur inti
- aset branding dan launcher icon
- test baru
- dokumen demo/release
- laporan analisis lama
- folder visual QA
- file sementara/untracked

## Perubahan yang Jelas Bagian dari V1

Kategori ini layak dipertimbangkan untuk commit RC:

- `lib/`
- `test/`
- `pubspec.yaml`
- `pubspec.lock`
- `assets/`
- `android/app/src/main/...`
- `ios/Runner/...`
- `web/`
- `analysis_options.yaml`
- `.gitignore`
- `analysis_reports/demo_pack_v1.md`
- `analysis_reports/demo_checklist_1_page_v1.md`
- `analysis_reports/demo_seed_notes_v1.md`
- `analysis_reports/demo_dry_run_result_v1.md`
- `analysis_reports/release_notes_v1_rc.md`
- `analysis_reports/release_candidate_git_audit.md`

## Perlu Ditinjau Sebelum Commit

Kategori ini perlu dicek manual sebelum ikut commit:

- `analysis_reports/latest_analyze_info.txt`
- `analysis_reports/latest_analyze_info_after_bulk.txt`
- `analysis_reports/visual_qa/`
- `flutter_01.png`
- `test-results/`
- `scripts/`

Alasan:

- bisa berupa output lokal sementara
- bisa besar atau tidak relevan untuk source release
- bisa memperbesar commit tanpa manfaat langsung untuk aplikasi

## Risiko Jika Commit Semua

- Commit menjadi terlalu besar dan sulit direview.
- Artefak lokal/temporary dapat ikut masuk repository.
- Riwayat git sulit dibaca bila nanti perlu rollback sebagian.

## Rekomendasi

Gunakan salah satu opsi:

### Opsi A: Commit RC Besar tetapi Terpilih

Stage hanya file aplikasi, test, aset, dan dokumen RC final.

Kelebihan:

- semua perubahan V1 tersimpan.
- tidak membawa artefak sementara.

Kekurangan:

- commit tetap besar.

### Opsi B: Pecah Menjadi Beberapa Commit

Contoh:

1. `feat: add V1 admin mentor operations`
2. `feat: add approval queue and local persistence`
3. `feat: align zero gadget and notifications`
4. `style: apply Solarium controlled glass UI`
5. `test: add V1 regression and e2e coverage`
6. `docs: add V1 demo and release notes`

Kelebihan:

- lebih mudah direview.
- lebih mudah rollback.

Kekurangan:

- butuh staging lebih teliti.

### Opsi C: Jangan Commit Dulu

Gunakan ini bila demo sangat dekat dan risiko staging salah lebih besar daripada manfaat commit.

Kelebihan:

- tidak mengunci commit besar yang belum direview.

Kekurangan:

- belum ada checkpoint git.

## Rekomendasi Final

Untuk kondisi saat ini, pilihan paling aman adalah Opsi A jika ingin checkpoint cepat, tetapi tetap exclude:

- `test-results/`
- `flutter_01.png`
- laporan analisis lama yang bukan dokumen RC

Jika masih ada waktu sebelum presentasi, Opsi B lebih sehat secara engineering.
