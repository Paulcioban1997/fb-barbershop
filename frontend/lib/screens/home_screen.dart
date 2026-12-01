import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../config/app_constants.dart';
import '../data/haircut_data.dart';
import '../data/services_data.dart';
import '../models/haircut_style.dart';
import '../widgets/custom_footer.dart';
import 'booking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scroll = ScrollController();
  final _services = GlobalKey();
  final _offers = GlobalKey();
  final _gallery = GlobalKey();
  final _contact = GlobalKey();
  bool _showAll = false;
  static const _gold = AppColors.gold;
  static const _line = Color(0x44D2AD6D);
  static const _hero = 'assets/images/gallery/haircut_12.png';

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _top() {
    if (_scroll.hasClients) {
      _scroll.animateTo(0, duration: const Duration(milliseconds: 450), curve: Curves.easeOut);
    }
  }

  void _jump(GlobalKey key) {
    final target = key.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 450), curve: Curves.easeOut, alignment: 0.03);
    }
  }

  void _book({String? service, String? style}) {
    Navigator.pushNamed(context, '/booking', arguments: BookingScreenArguments(selectedService: service, selectedStyle: style));
  }

  Widget _photo(String path, {BoxFit fit = BoxFit.cover, Alignment alignment = Alignment.center}) =>
    Image.asset(path, fit: fit, alignment: alignment, width: double.infinity, height: double.infinity,
      errorBuilder: (_, __, ___) => const ColoredBox(color: AppColors.section, child: Center(child: Icon(Icons.content_cut, color: _gold, size: 42))));

  Widget _cta(String label, VoidCallback action, {bool outline = false}) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(7));
    final child = Row(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.calendar_month_outlined, size: 19),
      const SizedBox(width: 9),
      Flexible(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700))),
      const SizedBox(width: 8),
      const Icon(Icons.arrow_forward, size: 16),
    ]);
    return outline
      ? OutlinedButton(onPressed: action, style: OutlinedButton.styleFrom(foregroundColor: _gold, side: const BorderSide(color: _gold), shape: shape, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13)), child: child)
      : ElevatedButton(onPressed: action, style: ElevatedButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, shape: shape, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13)), child: child);
  }

  Widget _heading(String eyebrow, String title, String description) => Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(eyebrow, textAlign: TextAlign.center, style: const TextStyle(color: _gold, fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.w700)),
      const SizedBox(height: 10),
      Text(title, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Georgia', fontSize: 34, height: 1.1, fontWeight: FontWeight.w700)),
      const SizedBox(height: 10),
      Text(description, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, height: 1.5)),
      const SizedBox(height: 25),
    ],
  );

  Widget _section(Widget child, {Key? key}) => Padding(
    key: key, padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 36),
    child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1160), child: SizedBox(width: double.infinity, child: child))),
  );

  Widget _nav(bool mobile) {
    final links = <String, VoidCallback>{
      'Accueil': _top, 'Services': () => _jump(_services), 'Promotions': () => _jump(_offers),
      'Galerie': () => _jump(_gallery), 'Contact': () => _jump(_contact),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: mobile ? 14 : 30, vertical: 12),
      decoration: const BoxDecoration(color: Color(0xFF101010), border: Border(bottom: BorderSide(color: _line))),
      child: Row(children: [
        InkWell(onTap: _top, child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.content_cut, color: _gold, size: 29), const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('FB BARBERSHOP', style: TextStyle(fontFamily: 'Georgia', fontSize: mobile ? 15 : 20, fontWeight: FontWeight.w700)),
            const Text('COIFFURE  •  BARBE  •  STYLE', style: TextStyle(color: _gold, letterSpacing: 1.2, fontSize: 9)),
          ]),
        ])),
        const Spacer(),
        if (mobile)
          PopupMenuButton<String>(tooltip: 'Menu', color: AppColors.section, onSelected: (value) => links[value]?.call(),
            itemBuilder: (_) => links.keys.map((label) => PopupMenuItem(value: label, child: Text(label))).toList(), icon: const Icon(Icons.menu))
        else ...[
          for (final link in links.entries) TextButton(onPressed: link.value, child: Text(link.key, style: const TextStyle(color: AppColors.textPrimary))),
          const SizedBox(width: 16), _cta('Réserver', _book, outline: true),
        ],
      ]),
    );
  }

  Widget _banner(bool mobile) {
    // The old hero asset is a collage with lettering. Use a single
    // existing haircut photo instead, and keep copy outside the image.
    final photo = ClipRect(
      child: Stack(fit: StackFit.expand, children: [
        _photo(_hero, alignment: Alignment.center),
        const DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0x00090909), Color(0x40090909), Color(0xE6090909)],
            stops: [0, .65, 1]),
        )),
      ]),
    );
    final copy = Padding(
      padding: EdgeInsets.fromLTRB(mobile ? 22 : 42, mobile ? 24 : 50, mobile ? 22 : 35, mobile ? 30 : 50),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('FB BARBERSHOP  /  VOTRE BARBIER', style: TextStyle(color: _gold, fontWeight: FontWeight.w700, letterSpacing: 1.5, fontSize: 11)),
          const SizedBox(height: 14),
          LayoutBuilder(builder: (_, c) => Text.rich(
            const TextSpan(children: [TextSpan(text: 'Votre style.\n'), TextSpan(text: 'Notre précision.', style: TextStyle(color: _gold))]),
            style: TextStyle(fontFamily: 'Georgia', fontSize: mobile ? (c.maxWidth < 320 ? 32 : 38) : (c.maxWidth < 450 ? 48 : 62), fontWeight: FontWeight.w800, height: 1.08),
          )),
          const SizedBox(height: 14),
          const Text('Coupes modernes, barbes soignées et finitions personnalisées. Prenez un moment pour vous.',
            style: TextStyle(color: Color(0xFFE8E2D8), fontSize: 16, height: 1.5)),
          const SizedBox(height: 20),
          Wrap(spacing: 12, runSpacing: 10, children: [
            _cta('Prendre rendez-vous', _book),
            OutlinedButton(onPressed: () => _jump(_services),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: _line), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
              child: const Text('Voir les tarifs')),
          ]),
          const SizedBox(height: 18),
          const Text('STYLE   •   PRÉCISION   •   CONFIANCE', style: TextStyle(color: _gold, fontSize: 10, letterSpacing: 1.1)),
        ],
      ),
    );
    return ColoredBox(
      color: const Color(0xFF101010),
      child: mobile
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            LayoutBuilder(builder: (_, c) => SizedBox(height: (c.maxWidth * .64).clamp(170.0, 290.0).toDouble(), child: photo)),
            copy,
          ])
        : Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1240),
            child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(flex: 11, child: copy),
              Expanded(flex: 10, child: SizedBox(height: 460, child: photo)),
            ]))),
    );
  }

  Widget _promotion() => _section(
    Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF2B2114), Color(0xFF11100E)]),
        border: Border.all(color: _gold), borderRadius: BorderRadius.circular(13)),
      child: LayoutBuilder(builder: (_, constraints) {
        final copy = Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('OFFRE DE BIENVENUE', style: TextStyle(color: _gold, letterSpacing: 2, fontSize: 12, fontWeight: FontWeight.bold)),
          SizedBox(height: 6),
          Text('20 % DE RABAIS', style: TextStyle(color: _gold, fontSize: 35, fontWeight: FontWeight.w900)),
          Text('Sur votre première coupe de cheveux.', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          SizedBox(height: 8),
          Text('Mentionnez BIENVENUE20 dans votre demande ou au salon. Offre réservée aux nouveaux clients, validée par le coiffeur.', style: TextStyle(color: AppColors.textSecondary, height: 1.4)),
        ]);
        final action = _cta('Profiter de l’offre', () => _book(service: servicesData.first.name));
        return constraints.maxWidth < 640
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [copy, const SizedBox(height: 18), action])
          : Row(children: [Expanded(child: copy), const SizedBox(width: 20), action]);
      }),
    ), key: _offers,
  );

  Widget _benefits() => _section(Wrap(alignment: WrapAlignment.center, spacing: 26, runSpacing: 16, children: [
    for (final item in const [(Icons.calendar_month_outlined, 'Réservation en ligne'), (Icons.content_cut, 'Coupes sur mesure'), (Icons.verified_outlined, 'Finition soignée')])
      Row(mainAxisSize: MainAxisSize.min, children: [Icon(item.$1, color: _gold, size: 24), const SizedBox(width: 10), Text(item.$2, style: const TextStyle(fontWeight: FontWeight.w600))]),
  ]));

  Widget _serviceList() => _section(Column(children: [
    _heading('LE SAVOIR-FAIRE', 'Nos services et tarifs', 'Choisissez votre prestation et envoyez votre demande de rendez-vous.'),
    LayoutBuilder(builder: (_, c) {
      final cols = c.maxWidth >= 900 ? 3 : c.maxWidth >= 570 ? 2 : 1;
      final w = (c.maxWidth - 16 * (cols - 1)) / cols;
      return Wrap(spacing: 16, runSpacing: 16, children: [
        for (var i = 0; i < servicesData.length; i++)
          SizedBox(width: w, child: Card(clipBehavior: Clip.antiAlias, margin: EdgeInsets.zero, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (i < 3) SizedBox(height: 155, width: double.infinity, child: _photo(haircutData[[1, 11, 5][i]].imagePath)),
            Padding(padding: const EdgeInsets.all(17), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Icon(servicesData[i].icon, color: _gold, size: 23), const SizedBox(width: 8), Expanded(child: Text(servicesData[i].name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)))]),
              const SizedBox(height: 8), Text(servicesData[i].description, style: const TextStyle(color: AppColors.textSecondary, height: 1.4)),
              const SizedBox(height: 12),
              Row(children: [Text(servicesData[i].price, style: const TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.w800)), const Spacer(),
                TextButton(onPressed: () => _book(service: servicesData[i].name), child: const Text('Réserver →'))]),
            ])),
          ]))),
      ]);
    }),
  ]), key: _services);

  void _openStyle(HaircutStyle style) {
    showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.section, title: Text(style.name),
      content: SingleChildScrollView(child: SizedBox(width: 420, child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(height: 230, child: _photo(style.imagePath, fit: BoxFit.contain)),
        const SizedBox(height: 12), Text(style.description),
      ]))),
      actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Fermer')),
        TextButton(onPressed: () { Navigator.pop(dialogContext); _book(style: style.name); }, child: const Text('Choisir ce style'))],
    ));
  }

  Widget _galleryList() => _section(Column(children: [
    _heading('INSPIRATION', 'Trouvez votre prochaine coupe', 'Une sélection de styles pour préparer votre rendez-vous.'),
    LayoutBuilder(builder: (_, c) {
      final cols = c.maxWidth >= 1000 ? 4 : c.maxWidth >= 550 ? 3 : 2;
      final w = (c.maxWidth - 12 * (cols - 1)) / cols;
      return Wrap(spacing: 12, runSpacing: 12, children: [
        for (final style in (_showAll ? haircutData : haircutData.take(6)))
          SizedBox(width: w, child: Card(margin: EdgeInsets.zero, clipBehavior: Clip.antiAlias, child: InkWell(onTap: () => _openStyle(style), child: Column(children: [
            SizedBox(height: w * .86, width: double.infinity, child: _photo(style.imagePath)),
            Padding(padding: const EdgeInsets.all(10), child: Column(children: [
              Text(style.name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
              TextButton(onPressed: () => _book(style: style.name), child: const Text('Choisir')),
            ])),
          ])))),
      ]);
    }),
    const SizedBox(height: 18),
    OutlinedButton(onPressed: () => setState(() => _showAll = !_showAll), child: Text(_showAll ? 'Voir moins' : 'Voir tous les styles')),
  ]), key: _gallery);

  Widget _finalCta() => _section(Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 36),
    decoration: BoxDecoration(color: const Color(0xFF1A1611), border: Border.all(color: _line), borderRadius: BorderRadius.circular(14)),
    child: Column(children: [
      _heading('À VOTRE TOUR', 'Prêt pour un nouveau look ?', 'Choisissez votre service, votre date et votre heure. Le salon vous confirmera votre demande.'),
      _cta('Réserver maintenant', _book),
      const SizedBox(height: 14), Text(AppConstants.phoneNumber, style: const TextStyle(color: _gold, fontWeight: FontWeight.w600)),
    ]),
  ));

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 860;
    return Scaffold(
      body: SafeArea(child: Column(children: [
        _nav(mobile),
        Expanded(child: SingleChildScrollView(controller: _scroll, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _banner(mobile), _promotion(), _benefits(), _serviceList(), _galleryList(), _finalCta(),
          KeyedSubtree(key: _contact, child: CustomFooter(onAccueil: _top, onServices: () => _jump(_services), onGalerie: () => _jump(_gallery), onBooking: _book)),
        ]))),
      ])),
      bottomNavigationBar: mobile ? SafeArea(child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        decoration: const BoxDecoration(color: AppColors.background, border: Border(top: BorderSide(color: _line))),
        child: _cta('Prendre rendez-vous', _book),
      )) : null,
    );
  }
}
