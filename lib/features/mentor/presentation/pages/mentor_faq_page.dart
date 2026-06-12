import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/widgets/solarium_card.dart';

class MentorFaqPage extends StatefulWidget {
  final bool isDark;
  final Color accentColor;
  final VoidCallback? onBack;

  const MentorFaqPage({
    super.key,
    required this.isDark,
    required this.accentColor,
    this.onBack,
  });

  @override
  State<MentorFaqPage> createState() => _MentorFaqPageState();
}

class _MentorFaqPageState extends State<MentorFaqPage> {
  final TextEditingController _searchController = TextEditingController();
  late final List<_FaqItem> _allFaqs;
  List<_FaqItem> _filteredFaqs = [];

  @override
  void initState() {
    super.initState();
    _allFaqs = [
      _FaqItem(
        category: 'Pendaftaran',
        question: 'Bagaimana cara mendaftarkan santri baru?',
        answer:
            'Klik ikon "Lainnya" di sudut kanan bawah atau tombol "Kelola Santri", lalu pilih "Pendaftaran Baru". Masukkan data inti santri seperti nama, target hafalan, wilayah, wali, dan tahun masuk. Pengajuan akan masuk antrean Admin sebelum santri aktif.',
        icon: Icons.person_add_alt_1_rounded,
        color: widget.accentColor,
      ),
      _FaqItem(
        category: 'Bimbingan',
        question:
            'Bagaimana cara menambahkan santri yang sudah terdaftar ke bimbingan saya?',
        answer:
            'Jika santri sudah disetujui Admin tetapi belum memiliki pembimbing, gunakan opsi "Tambah Santri". Anda dapat mencari santri belum dibina dan menambahkannya ke daftar bimbingan sesuai izin akses.',
        icon: Icons.group_add_rounded,
        color: Colors.green,
      ),
      _FaqItem(
        category: 'Setoran',
        question: 'Bagaimana cara input setoran murajaah/hafalan?',
        answer:
            'Buka tab "Penerimaan Setoran" atau klik cepat tombol "+" pada riwayat santri di "Daftar Bimbingan". Isi progres ayat dan nilai tajwid. Sistem akan otomatis menghitung akurasi dan persentase target.',
        icon: Icons.menu_book_rounded,
        color: Colors.orange,
      ),
      _FaqItem(
        category: 'Evaluasi',
        question: 'Kapan evaluasi mingguan muncul dan apa fungsinya?',
        answer:
            'Ringkasan Mingguan digunakan untuk melihat catatan bimbingan selama sepekan. Data ini menjadi landasan tindak lanjut mentor dan laporan ke Admin Pesantren.',
        icon: Icons.pending_actions_rounded,
        color: Colors.purple,
      ),
      _FaqItem(
        category: 'Sistem',
        question: 'Mengapa santri tidak muncul di riwayat saya?',
        answer:
            'Santri hanya muncul jika masih berada dalam bimbingan Anda. Jika tidak terlihat, kemungkinan santri belum disetujui Admin, belum ditugaskan, atau sudah dipindahkan ke mentor lain melalui proses persetujuan.',
        icon: Icons.sync_problem_rounded,
        color: Colors.redAccent,
      ),
    ];
    _filteredFaqs = _allFaqs;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchQueryChanged(String query) {
    setState(() {
      _filteredFaqs =
          _allFaqs
              .where(
                (faq) =>
                    faq.question.toLowerCase().contains(query.toLowerCase()) ||
                    faq.answer.toLowerCase().contains(query.toLowerCase()) ||
                    faq.category.toLowerCase().contains(query.toLowerCase()),
              )
              .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Elegant Back Button
          if (widget.onBack != null) ...[
            InkWell(
              onTap: () {
                widget.onBack!();
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: widget.accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 14,
                      color: widget.accentColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Kembali ke Opsi',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: widget.accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Header Teks
          Text(
            'Panduan & FAQ',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: widget.isDark ? Colors.white : const Color(0xFF1C1917),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Temukan jawaban atas pertanyaan umum terkait operasional pembimbingan SmartSantren',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 24),

          // Search Bar
          SolariumCard(
            margin: EdgeInsets.zero,
            padding: EdgeInsets.zero,
            borderRadius: 16,
            enableBlur: false,
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchQueryChanged,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: widget.isDark ? Colors.white : Colors.black87,
              ),
              decoration: InputDecoration(
                hintText: 'Cari panduan (mis. "Setoran" atau "Tambah Santri")',
                hintStyle: GoogleFonts.plusJakartaSans(
                  color: Colors.grey,
                  fontSize: 13,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: widget.accentColor,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),

          // FAQ List
          if (_filteredFaqs.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 48,
                      color: Colors.grey.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tidak ada panduan yang cocok dengan pencarian Anda.',
                      style: GoogleFonts.plusJakartaSans(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: ListView.separated(
                key: ValueKey(_filteredFaqs.length),
                padding: const EdgeInsets.only(bottom: 120),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _filteredFaqs.length,
                separatorBuilder:
                    (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  return _FaqAccordion(
                    item: _filteredFaqs[index],
                    isDark: widget.isDark,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _FaqItem {
  final String category;
  final String question;
  final String answer;
  final IconData icon;
  final Color color;

  _FaqItem({
    required this.category,
    required this.question,
    required this.answer,
    required this.icon,
    required this.color,
  });
}

class _FaqAccordion extends StatefulWidget {
  final _FaqItem item;
  final bool isDark;

  const _FaqAccordion({required this.item, required this.isDark});

  @override
  State<_FaqAccordion> createState() => _FaqAccordionState();
}

class _FaqAccordionState extends State<_FaqAccordion>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _controller;
  late Animation<double> _iconTurns;
  late Animation<double> _heightFactor;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _iconTurns = Tween<double>(
      begin: 0.0,
      end: 0.5,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _heightFactor = _controller.drive(CurveTween(curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Elegant glassmorphic container using SolariumCard
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      borderRadius: 20,
      enableBlur: true,
      child: InkWell(
        onTap: _handleTap,
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: widget.item.color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.item.icon,
                      color: widget.item.color,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.item.category.toUpperCase(),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: widget.item.color,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.item.question,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color:
                                widget.isDark ? Colors.white : Colors.black87,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  RotationTransition(
                    turns: _iconTurns,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: widget.isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            ClipRect(
              child: AnimatedBuilder(
                animation: _controller.view,
                builder: _buildChildren,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(68, 0, 24, 20),
                  child: Text(
                    widget.item.answer,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      height: 1.6,
                      color: widget.isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChildren(BuildContext context, Widget? child) {
    return Align(
      heightFactor: _heightFactor.value,
      alignment: Alignment.topCenter,
      child: child,
    );
  }
}
