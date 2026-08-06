import 'models.dart';

/// بيانات تجريبية — استبدل قوائم المنتجات والأسعار ببياناتك الحقيقية هنا.
class Catalog {
  Catalog._();

  static const categories = <Category>[
    Category(id: 'meds', name: 'الأدوية', emoji: '💊', colorValue: 0xFFE3F5F0),
    Category(id: 'vitamins', name: 'الفيتامينات والمكملات', emoji: '💪', colorValue: 0xFFFFF4E0),
    Category(id: 'skin', name: 'العناية بالبشرة', emoji: '✨', colorValue: 0xFFFBEFFF),
    Category(id: 'personal', name: 'العناية الشخصية', emoji: '🧴', colorValue: 0xFFE7F3FF),
    Category(id: 'baby', name: 'الأم والرضيع', emoji: '🍼', colorValue: 0xFFFFEDEF),
    Category(id: 'devices', name: 'الأجهزة الطبية', emoji: '🌡️', colorValue: 0xFFE8F6EC),
    Category(id: 'sun', name: 'الحماية من الشمس', emoji: '🌞', colorValue: 0xFFFFF4E0),
    Category(id: 'firstaid', name: 'الإسعافات الأولية', emoji: '🩹', colorValue: 0xFFF1F0FF),
  ];

  static const products = <Product>[
    // ─── الأدوية ───
    Product(
      id: 'p1',
      name: 'بانادول أدفانس أقراص',
      categoryId: 'meds',
      price: 12.50,
      oldPrice: 14,
      unit: '24 قرص',
      description: 'مسكن للألم وخافض للحرارة يعمل بسرعة. مناسب للصداع وآلام العضلات والأسنان.',
      emoji: '💊',
      tags: ['مسكن', 'خافض حرارة'],
    ),
    Product(
      id: 'p2',
      name: 'بروفين أقراص 400 مجم',
      categoryId: 'meds',
      price: 24,
      unit: '20 قرص',
      isRx: true,
      description: 'مضاد للالتهاب ومسكن للآلام الخفيفة والمتوسطة. يصرف بوصفة طبية.',
      emoji: '🧪',
      tags: ['مضاد التهاب'],
    ),
    Product(
      id: 'p3',
      name: 'تلفاست 120 مجم',
      categoryId: 'meds',
      price: 38.50,
      oldPrice: 42,
      unit: '10 أقراص',
      description: 'مضاد هيستامين للحساسية الموسمية بدون نعاس. يخفف العطس وسيلان الأنف.',
      emoji: '🤧',
      tags: ['حساسية'],
    ),
    Product(
      id: 'p4',
      name: 'كونجابلكس كبسولات',
      categoryId: 'meds',
      price: 27,
      unit: '10 كبسولات',
      description: 'لعلاج أعراض البرد والإنفلونزا واحتقان الأنف مع خافض للحرارة.',
      emoji: '🥶',
      tags: ['برد', 'إنفلونزا'],
    ),
    Product(
      id: 'p5',
      name: 'بروسبان شراب',
      categoryId: 'meds',
      price: 42,
      oldPrice: 48,
      unit: '200 مل',
      description: 'مذيب للبلغم وطارد له ومهدئ للسعال. مناسب للكبار والأطفال.',
      emoji: '🫁',
      tags: ['كحة', 'بلغم'],
    ),
    Product(
      id: 'p6',
      name: 'فلاجيل أقراص 500 مجم',
      categoryId: 'meds',
      price: 17.50,
      unit: '20 قرص',
      isRx: true,
      description: 'مضاد حيوي لعلاج الالتهابات البكتيرية والأميبا. يصرف بوصفة طبية.',
      emoji: '🧫',
      tags: ['مضاد حيوي'],
    ),
    Product(
      id: 'p7',
      name: 'أمبيكلوكس كبسولات',
      categoryId: 'meds',
      price: 15,
      unit: '8 كبسولات',
      isRx: true,
      description: 'مضاد حيوي واسع المدى لعلاج العدوى البكتيرية. يصرف بوصفة طبية.',
      emoji: '💉',
      tags: ['مضاد حيوي'],
    ),
    Product(
      id: 'p8',
      name: 'مالوكس شراب',
      categoryId: 'meds',
      price: 33,
      oldPrice: 38,
      unit: '200 مل',
      description: 'مضاد للحموضة وعلاج عسر الهضم وحالات ارتجاع المريء.',
      emoji: '🔥',
      tags: ['حموضة', 'عسر هضم'],
    ),

    // ─── الفيتامينات والمكملات ───
    Product(
      id: 'v1',
      name: 'سينتروم أقراص',
      categoryId: 'vitamins',
      price: 210,
      oldPrice: 235,
      unit: '30 قرص',
      description: 'فيتامينات ومعادن متعددة لدعم المناعة والطاقة اليومية للبالغين.',
      emoji: '🌈',
      tags: ['متعددة', 'مناعة'],
    ),
    Product(
      id: 'v2',
      name: 'أوميجا 3 كبسولات',
      categoryId: 'vitamins',
      price: 120,
      oldPrice: 140,
      unit: '30 كبسولة',
      description: 'دعم صحة القلب والدماغ والمفاصل بأحماض أوميجا 3 الدهنية النقية.',
      emoji: '🐟',
      tags: ['قلب', 'دماغ'],
    ),
    Product(
      id: 'v3',
      name: 'فيتامين C فوار',
      categoryId: 'vitamins',
      price: 35,
      unit: '20 قرص',
      description: 'فيتامين C بتركيز عالٍ لتقوية المناعة ومقاومة الإجهاد.',
      emoji: '🍊',
      tags: ['مناعة'],
    ),
    Product(
      id: 'v4',
      name: 'مغنيسيوم 400 مجم',
      categoryId: 'vitamins',
      price: 130,
      unit: '30 قرص',
      description: 'لصحة العضلات والأعصاب وتقليل الإجهاد وتحسين جودة النوم.',
      emoji: '⚡',
      tags: ['عضلات', 'نوم'],
    ),
    Product(
      id: 'v5',
      name: 'زنك 50 مجم',
      categoryId: 'vitamins',
      price: 95,
      unit: '30 قرص',
      description: 'مهم لنمو الشعر والبشرة ودعم الجهاز المناعي.',
      emoji: '💇',
      tags: ['شعر', 'مناعة'],
    ),
    Product(
      id: 'v6',
      name: 'كولاجين سائل أمبولات',
      categoryId: 'vitamins',
      price: 260,
      oldPrice: 300,
      unit: '10 أمبولات',
      description: 'لبشرة مشدودة ومرنة ودعم صحة المفاصل والشعر.',
      emoji: '🌸',
      tags: ['بشرة', 'شعر'],
    ),
    Product(
      id: 'v7',
      name: 'فيتامين د 5000 وحدة',
      categoryId: 'vitamins',
      price: 85,
      unit: '60 قرص',
      description: 'لتعويض نقص فيتامين د وتقوية العظام والأسنان.',
      emoji: '☀️',
      tags: ['عظام', 'مناعة'],
    ),
    Product(
      id: 'v8',
      name: 'حديد (فيروز) كبسولات',
      categoryId: 'vitamins',
      price: 65,
      unit: '30 كبسولة',
      description: 'لعلاج أنيميا نقص الحديد خاصة للحوامل والرياضيين.',
      emoji: '🔴',
      tags: ['أنيميا', 'طاقة'],
    ),

    // ─── العناية بالبشرة ───
    Product(
      id: 's1',
      name: 'سيرافي غسول للبشرة',
      categoryId: 'skin',
      price: 420,
      oldPrice: 470,
      unit: '473 مل',
      description: 'غسول مرطب يقوي حاجز البشرة الحساسة ويزيل الشوائب بلطف.',
      emoji: '🧼',
      tags: ['حساسة', 'مرطب'],
    ),
    Product(
      id: 's2',
      name: 'يوسيرين كريم مرطب',
      categoryId: 'skin',
      price: 300,
      unit: '150 مل',
      description: 'ترطيب عميق للبشرة الجافة وحماية من فقدان الرطوبة طوال اليوم.',
      emoji: '🧴',
      tags: ['جافة', 'ترطيب'],
    ),
    Product(
      id: 's3',
      name: 'لاروش بوزيه تريت',
      categoryId: 'skin',
      price: 550,
      oldPrice: 600,
      unit: '30 مل',
      description: 'علاج حب الشباب وآثاره بمكوّنات مضادة للبكتيريا المسببة له.',
      emoji: '🧿',
      tags: ['حبوب', 'علاج'],
    ),
    Product(
      id: 's4',
      name: 'نيفيا كريم مرطب',
      categoryId: 'skin',
      price: 75,
      unit: '100 مل',
      description: 'المرطب الكلاسيكي للوجه واليدين لجميع أنواع البشرة.',
      emoji: '🤲',
      tags: ['ترطيب'],
    ),
    Product(
      id: 's5',
      name: 'تونر مقشر لطيف',
      categoryId: 'skin',
      price: 140,
      oldPrice: 165,
      unit: '200 مل',
      description: 'يقيّض المسام وينظف البشرة بعمق ويوحّد لونها.',
      emoji: '🍃',
      tags: ['تونر', 'مسام'],
    ),

    // ─── العناية الشخصية ───
    Product(
      id: 'c1',
      name: 'معجون أسنان كولجيت',
      categoryId: 'personal',
      price: 45,
      unit: '150 جم',
      description: 'حماية كاملة من التسوس مع نضارة نفس مطولة.',
      emoji: '🪥',
      tags: ['أسنان'],
    ),
    Product(
      id: 'c2',
      name: 'فرشاة أسنان أورال بي',
      categoryId: 'personal',
      price: 55,
      unit: '2 فرشاة',
      description: 'شعيرات ناعمة لتنظيف عميق وحماية اللثة.',
      emoji: '✨',
      tags: ['أسنان'],
    ),
    Product(
      id: 'c3',
      name: 'دوف صابون ترطيب',
      categoryId: 'personal',
      price: 70,
      unit: '3 قطع',
      description: 'نظافة وترطيب متوازن لبشرة صحية.',
      emoji: '🫧',
      tags: ['استحمام'],
    ),
    Product(
      id: 'c4',
      name: 'شامبو ضد القشرة',
      categoryId: 'personal',
      price: 165,
      unit: '400 مل',
      description: 'يقضي على القشرة ويهدئ فروة الرأس المتهيجة.',
      emoji: '🚿',
      tags: ['شعر', 'قشرة'],
    ),
    Product(
      id: 'c5',
      name: 'جيل استحمام منعش',
      categoryId: 'personal',
      price: 95,
      oldPrice: 110,
      unit: '250 مل',
      description: 'رغوة غنية ورائحة منعشة تدوم طوال اليوم.',
      emoji: '🧖',
      tags: ['استحمام'],
    ),

    // ─── الأم والرضيع ───
    Product(
      id: 'b1',
      name: 'حفاضات أطفال مقاس 4',
      categoryId: 'baby',
      price: 240,
      oldPrice: 260,
      unit: '48 قطعة',
      description: 'امتصاص فائق وجفاف يدوم حتى 12 ساعة مع حماية من التسلل.',
      emoji: '👶',
      tags: ['حفاضات'],
    ),
    Product(
      id: 'b2',
      name: 'مناديل مبللة للأطفال',
      categoryId: 'baby',
      price: 35,
      unit: '80 منديل',
      description: 'ناعمة وآمنة على بشرة طفلك الحساسة، خالية من الكحول.',
      emoji: '🧻',
      tags: ['تنظيف'],
    ),
    Product(
      id: 'b3',
      name: 'حليب نيدو للأطفال',
      categoryId: 'baby',
      price: 280,
      unit: '1 كيلو',
      description: 'حليب مدعّم بالفيتامينات والمعادن للأطفال من 2 إلى 5 سنوات.',
      emoji: '🥛',
      tags: ['حليب'],
    ),
    Product(
      id: 'b4',
      name: 'كريم الحفاضات',
      categoryId: 'baby',
      price: 65,
      unit: '100 جم',
      description: 'يحمي بشرة الطفل من التهابات الحفاض ويهدئ الاحمرار.',
      emoji: '🧴',
      tags: ['حفاضات'],
    ),
    Product(
      id: 'b5',
      name: 'ماء غريب للأطفال',
      categoryId: 'baby',
      price: 45,
      unit: '120 مل',
      description: 'مهدئ لمغص الأطفال والانتفاخ ويحسن الهضم.',
      emoji: '🍼',
      tags: ['مغص'],
    ),

    // ─── الأجهزة الطبية ───
    Product(
      id: 'd1',
      name: 'ترمومتر ديجيتال',
      categoryId: 'devices',
      price: 120,
      unit: 'قطعة',
      description: 'قياس سريع ودقيق لدرجة الحرارة خلال ثوانٍ.',
      emoji: '🌡️',
      tags: ['حرارة'],
    ),
    Product(
      id: 'd2',
      name: 'جهاز قياس ضغط إلكتروني',
      categoryId: 'devices',
      price: 1450,
      oldPrice: 1600,
      unit: 'قطعة',
      description: 'قياس ضغط الدم في المنزل بسهولة مع ذاكرة للقراءات.',
      emoji: '🩺',
      tags: ['ضغط'],
    ),
    Product(
      id: 'd3',
      name: 'جهاز قياس السكر بالدم',
      categoryId: 'devices',
      price: 850,
      unit: 'قطعة',
      description: 'مراقبة مستوى السكر بدقة مع شرائط اختبار سريعة.',
      emoji: '🩸',
      tags: ['سكر'],
    ),
    Product(
      id: 'd4',
      name: 'مقياس الأكسجين (ميرامار)',
      categoryId: 'devices',
      price: 350,
      unit: 'قطعة',
      description: 'قياس نسبة الأكسجين في الدم ونبض القلب بدقة.',
      emoji: '🫀',
      tags: ['أكسجين'],
    ),

    // ─── الحماية من الشمس ───
    Product(
      id: 'u1',
      name: 'واقي شمس SPF50',
      categoryId: 'sun',
      price: 190,
      oldPrice: 220,
      unit: '50 مل',
      description: 'حماية عالية من أشعة الشمس فوق البنفسجية بملمس خفيف.',
      emoji: '🧴',
      tags: ['شمس', 'حماية'],
    ),
    Product(
      id: 'u2',
      name: 'جل بعد الشمس',
      categoryId: 'sun',
      price: 110,
      unit: '200 مل',
      description: 'يهدئ البشرة ويرطبها بعد التعرض للشمس.',
      emoji: '🌿',
      tags: ['تهدئة'],
    ),
    Product(
      id: 'u3',
      name: 'واقي شمس للأطفال SPF50',
      categoryId: 'sun',
      price: 160,
      unit: '100 مل',
      description: 'تركيبة لطيفة وآمنة لبشرة الأطفال الحساسة.',
      emoji: '👶',
      tags: ['أطفال', 'شمس'],
    ),

    // ─── الإسعافات الأولية ───
    Product(
      id: 'f1',
      name: 'كمامات طبية',
      categoryId: 'firstaid',
      price: 45,
      unit: '50 قطعة',
      description: 'كمامات طبية ثلاثية الطبقات بحماية موثوقة.',
      emoji: '😷',
      tags: ['وقاية'],
    ),
    Product(
      id: 'f2',
      name: 'بيتادين مطهر',
      categoryId: 'firstaid',
      price: 95,
      unit: '250 مل',
      description: 'مطهر للجروح والخدوش يمنع العدوى.',
      emoji: '🩹',
      tags: ['مطهر'],
    ),
    Product(
      id: 'f3',
      name: 'حقيبة إسعافات أولية',
      categoryId: 'firstaid',
      price: 320,
      oldPrice: 360,
      unit: 'حقيبة',
      description: 'مستلزمات كاملة للطوارئ: شاش، ضمادات، مقص، جبائر.',
      emoji: '🧰',
      tags: ['طوارئ'],
    ),
    Product(
      id: 'f4',
      name: 'شاش وضمادات معقمة',
      categoryId: 'firstaid',
      price: 60,
      unit: '10 قطع',
      description: 'لتضميد الجروح وحمايتها من التلوث.',
      emoji: '🤕',
      tags: ['تضميد'],
    ),
  ];

  static const branches = <Branch>[
    Branch(
      id: 'br1',
      name: 'فرع الدقي',
      area: 'الدقي',
      address: '5 شارع الشهيد باسم الكاتب، الدقي، الجيزة',
      phone: '0237440000',
      is24h: true,
      lat: 30.0380,
      lng: 31.2080,
      emoji: '🏪',
    ),
    Branch(
      id: 'br2',
      name: 'فرع مدينة نصر',
      area: 'مدينة نصر',
      address: '4 شارع الطيران، مدينة نصر، القاهرة',
      phone: '0222700000',
      is24h: true,
      lat: 30.0435,
      lng: 31.2353,
      emoji: '🏪',
    ),
    Branch(
      id: 'br3',
      name: 'فرع المعادي',
      area: 'المعادي',
      address: 'شارع 9، المعادي، القاهرة',
      phone: '0223580000',
      is24h: true,
      lat: 29.9606,
      lng: 31.2574,
      emoji: '🏪',
    ),
    Branch(
      id: 'br4',
      name: 'فرع مصر الجديدة',
      area: 'مصر الجديدة',
      address: 'شارع عبد العزيز فهمي، مصر الجديدة، القاهرة',
      phone: '0222410000',
      is24h: true,
      lat: 30.0941,
      lng: 31.3228,
      emoji: '🏪',
    ),
  ];

  /// المنتجات المعروضة كـ "عروض"
  static List<Product> get offers =>
      products.where((p) => p.hasDiscount).toList();

  /// المنتجات الأكثر مبيعًا (منتخبة يدويًا)
  static List<Product> get bestSellers {
    const ids = ['v1', 'v2', 's1', 'p1', 'b1', 'd2', 'u1', 'f2'];
    return ids
        .map((id) => products.where((p) => p.id == id).firstOrNull)
        .whereType<Product>()
        .toList();
  }

  static List<Product> productsByCategory(String categoryId) =>
      products.where((p) => p.categoryId == categoryId).toList();

  static Category categoryById(String id) =>
      categories.where((c) => c.id == id).firstOrNull ?? categories.first;

  static Product productById(String id) =>
      products.where((p) => p.id == id).firstOrNull ?? products.first;

  static List<Product> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return products;
    return products.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }
}

extension FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull {
    final it = iterator;
    return it.moveNext() ? it.current : null;
  }
}
