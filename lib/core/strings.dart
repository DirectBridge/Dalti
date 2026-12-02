// Lightweight trilingual strings: French (default), Arabic (RTL), English.
// Each entry = [fr, ar, en].

class S {
  static const langs = ['fr', 'ar', 'en'];

  static String get(String lang, String key) {
    final entry = _t[key];
    if (entry == null) return key;
    final i = langs.indexOf(lang);
    return entry[i < 0 ? 0 : i];
  }

  static const Map<String, List<String>> _t = {
    // General
    'app_name': ['Dalti', 'دالتي', 'Dalti'],
    'tagline': [
      'Votre tour, sans faire la chaîne.',
      'دورك… بلا ما تحبس في الطابور.',
      'Your turn, without standing in line.'
    ],
    'next': ['Suivant', 'التالي', 'Next'],
    'skip_onb': ['Passer', 'تخطي', 'Skip'],
    'start': ['Commencer', 'ابدأ', 'Get started'],
    'yes': ['Oui', 'نعم', 'Yes'],
    'no': ['Non', 'لا', 'No'],
    'cancel': ['Annuler', 'إلغاء', 'Cancel'],
    'confirm': ['Confirmer', 'تأكيد', 'Confirm'],
    'add': ['Ajouter', 'إضافة', 'Add'],
    'send': ['Envoyer', 'إرسال', 'Send'],
    'min': ['min', 'د', 'min'],
    'language': ['Langue', 'اللغة', 'Language'],

    // Onboarding
    'onb1_title': ['Fini la chaîne', 'وداعاً للطوابير', 'No more waiting lines'],
    'onb1_body': [
      'Réservez votre ticket à distance : poste, clinique, coiffeur ou restaurant.',
      'احجز تذكرتك عن بُعد: البريد، العيادة، الحلاق أو المطعم.',
      'Book your ticket remotely: post office, clinic, barber or restaurant.'
    ],
    'onb2_title': ['Suivez la file en direct', 'تابع الطابور مباشرة', 'Track the line live'],
    'onb2_body': [
      'Numéro en cours, personnes devant vous et temps d\'attente estimé.',
      'الرقم الحالي، عدد الأشخاص قبلك ووقت الانتظار المتوقع.',
      'Number now serving, people ahead of you and estimated wait.'
    ],
    'onb3_title': ['On vous prévient : c\'est Dalti !', 'ننبّهك: جا دورك!', 'We alert you: it\'s Dalti!'],
    'onb3_body': [
      'Recevez une alerte quand votre tour approche, puis montrez votre QR code à l\'accueil.',
      'استلم تنبيهاً عند اقتراب دورك، ثم قدّم رمز QR عند الاستقبال.',
      'Get an alert when your turn approaches, then show your QR code at the desk.'
    ],

    // Auth
    'login_title': ['Connexion', 'تسجيل الدخول', 'Sign in'],
    'login_sub': [
      'Entrez votre numéro mobile algérien. Pas besoin d\'email.',
      'أدخل رقم هاتفك الجزائري. لا حاجة للبريد الإلكتروني.',
      'Enter your Algerian mobile number. No email needed.'
    ],
    'full_name': ['Nom et prénom', 'الاسم واللقب', 'Full name'],
    'phone': ['Numéro de téléphone', 'رقم الهاتف', 'Phone number'],
    'invalid_phone': [
      'Numéro invalide (ex : 0555 12 34 56)',
      'رقم غير صالح (مثال: 0555123456)',
      'Invalid number (e.g. 0555 12 34 56)'
    ],
    'invalid_name': ['Entrez votre nom', 'أدخل اسمك', 'Enter your name'],
    'send_code': ['Recevoir le code par SMS', 'استلام الرمز عبر SMS', 'Get the code by SMS'],
    'otp_title': ['Vérification', 'التحقق', 'Verification'],
    'otp_sub': ['Saisissez le code à 6 chiffres envoyé par SMS au', 'أدخل الرمز المكون من 6 أرقام المرسل إلى', 'Enter the 6-digit code sent by SMS to'],
    'demo_code': [
      'MVP : code de démonstration 123456',
      'نسخة تجريبية: الرمز 123456',
      'MVP: demo code 123456'
    ],
    'verify': ['Vérifier', 'تحقق', 'Verify'],
    'wrong_code': ['Code incorrect', 'رمز خاطئ', 'Wrong code'],
    'role_title': ['Vous êtes…', 'أنت…', 'You are…'],
    'role_client': ['Client / Citoyen', 'زبون / مواطن', 'Client / Citizen'],
    'role_client_desc': [
      'Je réserve des tickets et je suis la file à distance.',
      'أحجز التذاكر وأتابع الطابور عن بعد.',
      'I book tickets and follow the line remotely.'
    ],
    'role_provider': ['Gérant d\'établissement', 'مسيّر مؤسسة', 'Establishment manager'],
    'role_provider_desc': [
      'Je gère la file de ma clinique, mon bureau de poste, mon salon…',
      'أسيّر طابور عيادتي، مكتب البريد، صالوني…',
      'I manage the line of my clinic, post office, salon…'
    ],
    'choose_establishment': ['Choisissez votre établissement', 'اختر مؤسستك', 'Choose your establishment'],

    // Client navigation
    'nav_home': ['Accueil', 'الرئيسية', 'Home'],
    'nav_tickets': ['Mon ticket', 'تذكرتي', 'My ticket'],
    'nav_history': ['Historique', 'السجل', 'History'],
    'nav_profile': ['Profil', 'حسابي', 'Profile'],

    // Home
    'hello': ['Salam', 'السلام عليكم', 'Salam'],
    'home_question': [
      'Où allez-vous aujourd\'hui ?',
      'وين حاب تتفادى الطابور اليوم؟',
      'Where do you want to skip the line today?'
    ],
    'search_hint': ['Rechercher un établissement, une commune…', 'ابحث عن مؤسسة أو بلدية…', 'Search a place or town…'],
    'all_wilayas': ['Toutes les wilayas', 'كل الولايات', 'All wilayas'],
    'wilaya': ['Wilaya', 'الولاية', 'Wilaya'],
    'cat_all': ['Tout', 'الكل', 'All'],
    'cat_clinic': ['Cliniques', 'عيادات', 'Clinics'],
    'cat_post': ['Poste', 'البريد', 'Post'],
    'cat_barber': ['Coiffeurs', 'حلاقون', 'Barbers'],
    'cat_restaurant': ['Restaurants', 'مطاعم', 'Restaurants'],
    'rush_title': ['Jour d\'affluence à la poste', 'يوم ازدحام في البريد', 'Rush day at the post office'],
    'rush_body': [
      'Du 18 au 22 du mois et le samedi, les bureaux sont saturés. Prenez votre ticket à distance.',
      'من 18 إلى 22 من كل شهر ويوم السبت، المكاتب مكتظة. احجز تذكرتك عن بعد.',
      'From the 18th to the 22nd and on Saturdays offices are packed. Book remotely.'
    ],
    'active_ticket': ['Ticket en cours', 'تذكرتك الحالية', 'Active ticket'],
    'nearby': ['Établissements', 'المؤسسات', 'Places'],
    'results': ['résultats', 'نتيجة', 'results'],
    'people_ahead': ['personnes devant vous', 'أشخاص قبلك', 'people ahead of you'],
    'ahead': ['devant', 'قبلك', 'ahead'],
    'waiting': ['en attente', 'في الانتظار', 'waiting'],
    'est_wait': ['Attente estimée', 'الانتظار المتوقع', 'Estimated wait'],
    'now_serving': ['Numéro en cours', 'الرقم الحالي', 'Now serving'],
    'open': ['Ouvert', 'مفتوح', 'Open'],
    'paused': ['En pause', 'متوقف مؤقتاً', 'Paused'],
    'closed': ['Fermé', 'مغلق', 'Closed'],
    'no_results': ['Aucun établissement trouvé', 'لا توجد نتائج', 'No place found'],
    'km': ['km', 'كم', 'km'],

    // Establishment
    'reviews': ['Avis', 'التقييمات', 'Reviews'],
    'hours': ['Horaires', 'أوقات العمل', 'Opening hours'],
    'hours_value': [
      'Dim – Jeu · 08:00 – 16:30 (week-end ven. & sam. matin)',
      'الأحد – الخميس · 08:00 – 16:30',
      'Sun – Thu · 08:00 – 16:30'
    ],
    'services': ['Services / guichets', 'الخدمات / الشبابيك', 'Services / counters'],
    'best_time': ['Meilleur moment pour venir', 'أفضل وقت للحضور', 'Best time to go'],
    'quiet': ['calme', 'هادئ', 'quiet'],
    'busy': ['chargé', 'مزدحم', 'busy'],
    'take_ticket': ['Prendre un ticket', 'احجز تذكرة', 'Take a ticket'],
    'no_reviews': ['Pas encore d\'avis', 'لا توجد تقييمات بعد', 'No reviews yet'],

    // Booking
    'book_title': ['Réserver', 'الحجز', 'Book'],
    'choose_service': ['Choisissez le service', 'اختر الخدمة', 'Choose the service'],
    'mode_now': ['Ticket maintenant', 'تذكرة الآن', 'Ticket now'],
    'mode_appointment': ['Rendez-vous', 'موعد', 'Appointment'],
    'priority': ['Accès prioritaire', 'أولوية', 'Priority access'],
    'priority_desc': [
      'Personnes âgées, femmes enceintes, personnes handicapées. Justificatif à l\'accueil.',
      'كبار السن، الحوامل، ذوو الاحتياجات الخاصة. يُطلب إثبات عند الاستقبال.',
      'Elderly, pregnant women, people with disabilities. Proof checked at the desk.'
    ],
    'choose_day': ['Choisissez un jour', 'اختر يوماً', 'Choose a day'],
    'choose_slot': ['Choisissez un créneau', 'اختر توقيتاً', 'Choose a time slot'],
    'err_closed': ['Cette file est fermée pour le moment.', 'هذا الطابور مغلق حالياً.', 'This line is closed for now.'],
    'err_paused': ['File en pause, réessayez dans un instant.', 'الطابور متوقف مؤقتاً، أعد المحاولة بعد قليل.', 'Line paused, try again shortly.'],
    'err_duplicate': [
      'Vous avez déjà un ticket actif dans cet établissement.',
      'لديك تذكرة نشطة في هذه المؤسسة.',
      'You already have an active ticket here.'
    ],
    'err_slot': ['Choisissez un créneau', 'اختر توقيتاً', 'Pick a time slot'],
    'ticket_booked': ['Ticket réservé !', 'تم حجز التذكرة!', 'Ticket booked!'],
    'appointment_booked': ['Rendez-vous confirmé !', 'تم تأكيد الموعد!', 'Appointment confirmed!'],

    // Ticket
    'ticket_title': ['Mon ticket', 'تذكرتي', 'My ticket'],
    'your_number': ['Votre numéro', 'رقمك', 'Your number'],
    'status_waiting': ['Vous êtes dans la file', 'أنت في الطابور', 'You are in line'],
    'status_soon': [
      'Votre tour approche, mettez-vous en route !',
      'دورك قريب، توجّه الآن!',
      'Your turn is near, head over now!'
    ],
    'status_called': [
      'C\'est Dalti ! Présentez-vous au guichet.',
      'جا دورك! توجّه إلى الشباك.',
      'It\'s Dalti! Go to the counter.'
    ],
    'status_served': ['Servi, merci !', 'تمت الخدمة، شكراً!', 'Served, thank you!'],
    'status_skipped': ['Tour manqué', 'فاتك الدور', 'Turn missed'],
    'status_cancelled': ['Annulé', 'ملغاة', 'Cancelled'],
    'status_scheduled': ['Rendez-vous confirmé', 'موعد مؤكد', 'Appointment confirmed'],
    'show_qr': [
      'Montrez ce QR code à l\'accueil pour confirmer votre arrivée',
      'قدّم رمز QR هذا عند الاستقبال لتأكيد وصولك',
      'Show this QR code at the desk to confirm your arrival'
    ],
    'checked_in': ['Arrivée confirmée', 'تم تأكيد الوصول', 'Arrival confirmed'],
    'cancel_ticket': ['Annuler le ticket', 'إلغاء التذكرة', 'Cancel ticket'],
    'cancel_confirm': [
      'Voulez-vous vraiment annuler ce ticket ? Votre place sera libérée.',
      'هل تريد فعلاً إلغاء التذكرة؟ سيتم تحرير مكانك.',
      'Cancel this ticket? Your spot will be released.'
    ],
    'missed_rule': [
      'Si vous êtes absent à l\'appel, le guichet peut sauter votre ticket.',
      'إذا غبت عند النداء، يمكن للشباك تخطي تذكرتك.',
      'If you are absent when called, the counter may skip your ticket.'
    ],
    'alert_soon_title': ['Dalti approche !', 'دورك قريب!', 'Dalti is near!'],
    'alert_soon_body': [
      '{n} personne(s) devant vous à {place}.',
      '{n} شخص قبلك في {place}.',
      '{n} people ahead of you at {place}.'
    ],
    'alert_called_title': ['C\'est Dalti !', 'جا دورك!', 'It\'s Dalti!'],
    'alert_called_body': [
      'Ticket {code} : présentez-vous au guichet.',
      'التذكرة {code}: توجّه إلى الشباك.',
      'Ticket {code}: go to the counter.'
    ],
    'alert_skipped_body': [
      'Ticket {code} sauté : vous étiez absent.',
      'تم تخطي التذكرة {code} لغيابك.',
      'Ticket {code} skipped: you were absent.'
    ],
    'alert_served_body': [
      'Merci ! Notez votre visite à {place}.',
      'شكراً! قيّم زيارتك إلى {place}.',
      'Thanks! Rate your visit to {place}.'
    ],
    'sms_sent': ['SMS de secours envoyé', 'تم إرسال SMS احتياطي', 'Backup SMS sent'],
    'no_active': ['Aucun ticket actif', 'لا توجد تذاكر نشطة', 'No active ticket'],
    'no_active_sub': [
      'Trouvez un établissement et prenez votre ticket en quelques secondes.',
      'ابحث عن مؤسسة واحجز تذكرتك في ثوانٍ.',
      'Find a place and get your ticket in seconds.'
    ],
    'explore': ['Explorer', 'استكشف', 'Explore'],
    'appointments': ['Rendez-vous à venir', 'المواعيد القادمة', 'Upcoming appointments'],
    'in_line_now': ['Dans la file maintenant', 'في الطابور الآن', 'In line now'],

    // History & rating
    'history_empty': ['Pas encore d\'historique', 'لا يوجد سجل بعد', 'No history yet'],
    'rate': ['Noter', 'قيّم', 'Rate'],
    'rate_title': ['Comment s\'est passée votre visite ?', 'كيف كانت زيارتك؟', 'How was your visit?'],
    'comment_hint': ['Un commentaire (optionnel)', 'تعليق (اختياري)', 'A comment (optional)'],
    'thanks_review': ['Merci pour votre avis !', 'شكراً على تقييمك!', 'Thanks for your review!'],

    // Notifications & profile
    'notifications': ['Notifications', 'الإشعارات', 'Notifications'],
    'no_notifications': ['Aucune notification', 'لا توجد إشعارات', 'No notifications'],
    'alert_threshold': ['M\'alerter quand il reste', 'نبّهني عندما يبقى', 'Alert me when'],
    'persons_left': ['personne(s) devant moi', 'شخص قبلي', 'people are left ahead'],
    'sms_fallback': ['Alerte SMS de secours', 'تنبيه SMS احتياطي', 'Backup SMS alert'],
    'sms_desc': [
      'Si votre connexion internet est faible (MVP : simulé).',
      'في حال ضعف الإنترنت (تجريبي: محاكاة).',
      'If your internet is weak (MVP: simulated).'
    ],
    'demo_mode': ['Mode démo : file simulée en direct', 'وضع تجريبي: محاكاة الطابور', 'Demo mode: live simulated line'],
    'demo_desc': [
      'Les files avancent toutes seules pour la démonstration.',
      'الطوابير تتقدم تلقائياً للعرض.',
      'Lines move on their own for the demo.'
    ],
    'switch_role': ['Changer de rôle', 'تغيير الدور', 'Switch role'],
    'logout': ['Se déconnecter', 'تسجيل الخروج', 'Log out'],
    'about': ['À propos', 'حول التطبيق', 'About'],
    'about_text': [
      'Dalti v1.0 — MVP (données fictives, sans backend).',
      'دالتي 1.0 — نسخة تجريبية (بيانات وهمية، بدون خادم).',
      'Dalti v1.0 — MVP (dummy data, no backend).'
    ],
    'settings': ['Réglages', 'الإعدادات', 'Settings'],

    // Provider
    'nav_dashboard': ['File', 'الطابور', 'Queue'],
    'nav_scan': ['Scanner', 'مسح', 'Scan'],
    'nav_stats': ['Stats', 'إحصائيات', 'Stats'],
    'manager_of': ['Gérant de', 'مسيّر', 'Manager of'],
    'counter': ['Guichet / service', 'الشباك / الخدمة', 'Counter / service'],
    'call_next': ['Appeler le suivant', 'نداء التالي', 'Call next'],
    'skip': ['Sauter', 'تخطي', 'Skip'],
    'pause': ['Pause', 'إيقاف مؤقت', 'Pause'],
    'resume': ['Reprendre', 'استئناف', 'Resume'],
    'close_queue': ['Fermer', 'إغلاق', 'Close'],
    'open_queue': ['Ouvrir', 'فتح', 'Open'],
    'add_walkin': ['Ajouter un client sur place', 'إضافة زبون حاضر', 'Add walk-in client'],
    'walkin_name': ['Nom du client (optionnel)', 'اسم الزبون (اختياري)', 'Client name (optional)'],
    'walkin_added': ['Ticket sur place émis :', 'تم إصدار تذكرة:', 'Walk-in ticket issued:'],
    'served_today': ['Servis', 'تمت خدمتهم', 'Served'],
    'in_queue': ['En attente', 'في الانتظار', 'Waiting'],
    'avg_service': ['Temps moyen', 'متوسط الوقت', 'Avg time'],
    'skipped_today': ['Sautés', 'تم تخطيهم', 'Skipped'],
    'upcoming': ['Prochains clients', 'الزبائن القادمون', 'Next clients'],
    'online': ['En ligne', 'عبر التطبيق', 'Online'],
    'walkin': ['Sur place', 'حاضر', 'Walk-in'],
    'priority_short': ['Prioritaire', 'أولوية', 'Priority'],
    'arrived': ['Arrivé', 'وصل', 'Arrived'],
    'nobody': ['Personne dans la file', 'لا أحد في الطابور', 'Nobody in line'],
    'now_calling': ['Appel en cours', 'النداء الحالي', 'Now calling'],
    'queue_empty_call': ['Aucun client en attente', 'لا يوجد زبائن في الانتظار', 'No client waiting'],
    'scan_title': ['Vérification à l\'arrivée', 'التحقق عند الوصول', 'Arrival check-in'],
    'scan_sub': [
      'Scannez le QR du client ou saisissez son code ticket pour éviter les faux tickets.',
      'امسح رمز QR للزبون أو أدخل رمز التذكرة لتفادي التذاكر المزيفة.',
      'Scan the client QR or type the ticket code to block fake tickets.'
    ],
    'camera_note': [
      'Zone caméra — MVP : scan simulé',
      'منطقة الكاميرا — تجريبي: مسح محاكى',
      'Camera area — MVP: simulated scan'
    ],
    'scan_hint': ['Code ticket (ex : A-042)', 'رمز التذكرة (مثال: A-042)', 'Ticket code (e.g. A-042)'],
    'verify_ticket': ['Vérifier', 'تحقق', 'Verify'],
    'valid_ticket': ['Ticket valide — arrivée enregistrée', 'تذكرة صالحة — تم تسجيل الوصول', 'Valid ticket — arrival recorded'],
    'invalid_ticket': ['Ticket introuvable dans votre file', 'التذكرة غير موجودة في طابورك', 'Ticket not found in your line'],
    'already_checked': ['Déjà enregistré', 'مسجل مسبقاً', 'Already checked in'],
    'expected_arrivals': ['Clients en ligne attendus', 'زبائن التطبيق المنتظرون', 'Expected online clients'],
    'check_in': ['Enregistrer', 'تسجيل', 'Check in'],
    'simulate_scan': ['Simuler le scan', 'محاكاة المسح', 'Simulate scan'],
    'stats_title': ['Statistiques du jour', 'إحصائيات اليوم', 'Today\'s statistics'],
    'per_service': ['Par service', 'حسب الخدمة', 'Per service'],
    'no_show_rate': ['Taux d\'absence', 'نسبة الغياب', 'No-show rate'],
    'online_share': ['Clients via Dalti', 'زبائن دالتي', 'Clients via Dalti'],

    // ---- Added to match the Figma design ----
    'welcome_eyebrow': ['Votre temps compte', 'وقتك مهم', 'Your time matters'],
    'welcome_title': ['Moins d\'attente. Plus de liberté.', 'انتظر أقل، عش أكثر.', 'Less waiting. More freedom.'],
    'welcome_body': [
      'Prenez votre ticket à distance et suivez votre tour en temps réel, où que vous soyez.',
      'احجز تذكرتك وتابع دورك مباشرة أينما كنت.',
      'Take your ticket remotely and follow your turn in real time, wherever you are.'
    ],
    'create_account': ['Créer un compte', 'إنشاء حساب', 'Create an account'],
    'sign_in': ['Se connecter', 'تسجيل الدخول', 'Sign in'],
    'legal': [
      'En continuant, vous acceptez nos Conditions d\'utilisation et notre Politique de confidentialité.',
      'بمتابعة الاستخدام، أنت توافق على شروط الاستخدام وسياسة الخصوصية.',
      'By continuing, you accept our Terms of use and Privacy policy.'
    ],
    'your_ticket': ['Votre ticket', 'تذكرتك', 'Your ticket'],
    'two_before_you': ['2 personnes avant vous', 'شخصان قبلك', '2 people before you'],
    'turn_approaching': ['Votre tour approche', 'اقترب دورك', 'Your turn is near'],
    'register_eyebrow': ['Inscription', 'التسجيل', 'Sign up'],
    'login_eyebrow': ['Bon retour', 'مرحباً بعودتك', 'Welcome back'],
    'accept_terms': [
      'J\'accepte les conditions d\'utilisation et la politique de confidentialité.',
      'أوافق على شروط الاستخدام وسياسة الخصوصية.',
      'I accept the terms of use and privacy policy.'
    ],
    'have_account': ['Déjà un compte ? Se connecter', 'لديك حساب؟ سجّل الدخول', 'Already have an account? Sign in'],
    'no_account': ['Pas de compte ? Créer un compte', 'ليس لديك حساب؟ أنشئ حساباً', 'No account? Create one'],
    'otp_eyebrow': ['Vérification SMS', 'التحقق عبر SMS', 'SMS verification'],
    'resend_code': ['Renvoyer le code', 'إعادة إرسال الرمز', 'Resend code'],
    'role_note': [
      'Vous pourrez changer de rôle à tout moment depuis les réglages.',
      'يمكنك تغيير الدور في أي وقت من الإعدادات.',
      'You can switch role anytime from the settings.'
    ],
    'nav_alerts': ['Alertes', 'التنبيهات', 'Alerts'],
    'scan_entry_title': ['Scanner un QR code', 'مسح رمز QR', 'Scan a QR code'],
    'scan_entry_sub': ['Accédez directement à une file', 'ادخل الطابور مباشرة', 'Join a line directly'],
    'your_active_ticket': ['Votre ticket actif', 'تذكرتك النشطة', 'Your active ticket'],
    'soon_called': ['Vous êtes bientôt appelé', 'سيتم مناداتك قريباً', 'You\'ll be called soon'],
    'pill_waiting': ['En attente', 'في الانتظار', 'Waiting'],
    'pill_called': ['Appelé', 'تمت المناداة', 'Called'],
    'position': ['Position', 'الترتيب', 'Position'],
    'ordinal_suffix': ['e', '', 'th'],
    'est_time': ['Temps estimé', 'الوقت المتوقع', 'Est. time'],
    'follow': ['Suivre', 'تابع', 'Track'],
    'around_you': ['Autour de vous', 'بالقرب منك', 'Around you'],
    'institutions': ['Institutions disponibles', 'المؤسسات المتاحة', 'Available places'],
    'sorted_distance': ['Les plus proches d\'abord', 'الأقرب أولاً', 'Nearest first'],
    'persons': ['personnes', 'أشخاص', 'people'],
    'cat1_clinic': ['Clinique médicale', 'عيادة طبية', 'Medical clinic'],
    'cat1_post': ['Bureau de poste', 'مكتب بريد', 'Post office'],
    'cat1_barber': ['Salon de coiffure', 'صالون حلاقة', 'Barbershop'],
    'cat1_restaurant': ['Restaurant', 'مطعم', 'Restaurant'],
    'details': ['Détails', 'التفاصيل', 'Details'],
    'open_now': ['Ouvert maintenant', 'مفتوح الآن', 'Open now'],
    'current_line': ['File actuelle', 'الطابور الحالي', 'Current line'],
    'minutes': ['minutes', 'دقيقة', 'minutes'],
    'tip': ['Conseil', 'نصيحة', 'Tip'],
    'last_step': ['Dernière étape', 'الخطوة الأخيرة', 'Last step'],
    'take_ticket_q': ['Prendre votre ticket ?', 'تأخذ تذكرتك؟', 'Take your ticket?'],
    'book_appointment_q': ['Réserver un rendez-vous ?', 'حجز موعد؟', 'Book an appointment?'],
    'join_line_lead': [
      'Vous rejoindrez la file « {service} » à {place}.',
      'ستنضم إلى طابور «{service}» في {place}.',
      'You will join the "{service}" line at {place}.'
    ],
    'people_before': ['Personnes devant vous', 'أشخاص قبلك', 'People ahead'],
    'distance': ['Distance', 'المسافة', 'Distance'],
    'we_will_notify': [
      'Nous vous préviendrons quand il restera {n} personne(s) devant vous.',
      'سننبهك عندما يبقى {n} أشخاص قبلك.',
      'We will alert you when {n} people are left ahead of you.'
    ],
    'appointment_note': [
      'Présentez-vous 10 min avant votre créneau avec votre QR code.',
      'احضر قبل موعدك بـ 10 دقائق مع رمز QR.',
      'Come 10 min before your slot with your QR code.'
    ],
    'get_ticket': ['Obtenir mon ticket', 'احصل على تذكرتي', 'Get my ticket'],
    'confirm_appointment': ['Confirmer le rendez-vous', 'تأكيد الموعد', 'Confirm appointment'],
    'live_line': ['File en direct', 'الطابور مباشرة', 'Live line'],
    'live': ['EN DIRECT', 'مباشر', 'LIVE'],
    'you_are_next': ['Vous êtes le prochain !', 'أنت التالي!', 'You are next!'],
    'n_before_you': ['Encore {n} personne(s) avant vous', 'بقي {n} أشخاص قبلك', '{n} people before you'],
    'stay_close': ['Restez à proximité, nous vous alerterons.', 'ابقَ قريباً، سننبهك.', 'Stay nearby, we will alert you.'],
    'in_progress': ['En cours', 'الحالي', 'Serving'],
    'now': ['Maintenant', 'الآن', 'Now'],
    'your_position': ['Votre position', 'ترتيبك', 'Your position'],
    'in_line': ['dans la file', 'في الطابور', 'in line'],
    'progress': ['Progression', 'التقدم', 'Progress'],
    'your_wait': ['Votre attente', 'انتظارك', 'Your wait'],
    'ticket_taken': ['Ticket pris', 'وقت الحجز', 'Ticket taken'],
    'expected_time': ['Heure prévue', 'الوقت المتوقع', 'Expected time'],
    'checkin': ['Contrôle à l\'arrivée', 'التحقق عند الوصول', 'Arrival check-in'],
    'not_checked_in': ['Pas encore arrivé', 'لم يصل بعد', 'Not arrived yet'],
    'notif_enabled': [
      'Notification activée. Nous vous alerterons à {n} personne(s) avant votre tour.',
      'التنبيه مفعل. سننبهك عندما يبقى {n} أشخاص قبل دورك.',
      'Notification on. We will alert you {n} people before your turn.'
    ],
    'my_tickets_eyebrow': ['Vos réservations', 'حجوزاتك', 'Your bookings'],
    'tab_active': ['Actifs', 'النشطة', 'Active'],
    'activity': ['Activité', 'النشاط', 'Activity'],
    'mark_all_read': ['Tout marquer comme lu', 'تعليم الكل كمقروء', 'Mark all as read'],
    'today': ['Aujourd\'hui', 'اليوم', 'Today'],
    'no_notifications_sub': [
      'Vos alertes de file d\'attente apparaîtront ici.',
      'ستظهر تنبيهات الطابور هنا.',
      'Your queue alerts will appear here.'
    ],
    'your_account': ['Votre compte', 'حسابك', 'Your account'],
    'preferences': ['Préférences', 'التفضيلات', 'Preferences'],
    'account': ['Compte', 'الحساب', 'Account'],
    'switch_role_desc': ['Client ↔ gérant d\'établissement', 'زبون ↔ مسيّر مؤسسة', 'Client ↔ establishment manager'],
    'privacy': ['Confidentialité', 'الخصوصية', 'Privacy'],
    'privacy_desc': [
      'Seul votre numéro est partagé avec l\'établissement.',
      'يتم مشاركة رقمك فقط مع المؤسسة.',
      'Only your number is shared with the place.'
    ],
    'quick_access': ['Accès rapide', 'وصول سريع', 'Quick access'],
    'scan_intro': [
      'Placez le QR code de l\'établissement dans le cadre pour accéder à ses services.',
      'ضع رمز QR الخاص بالمؤسسة داخل الإطار للوصول إلى خدماتها.',
      'Place the establishment\'s QR code in the frame to access its services.'
    ],
    'flash_on': ['Lampe activée', 'المصباح مفعل', 'Torch on'],
    'flash_off': ['Activer la lampe', 'تشغيل المصباح', 'Turn on torch'],
    'where_qr': ['Où trouver le QR code ?', 'أين أجد رمز QR؟', 'Where is the QR code?'],
    'where_qr_desc': [
      'Il est affiché à l\'accueil ou au guichet de l\'établissement.',
      'يكون معروضاً عند الاستقبال أو الشباك.',
      'It is displayed at the reception or counter.'
    ],
    'establishment_code': ['Code de l\'établissement', 'رمز المؤسسة', 'Establishment code'],
    'continue': ['Continuer', 'متابعة', 'Continue'],
    'enter_code_manually': ['Saisir un code manuellement', 'إدخال الرمز يدوياً', 'Enter a code manually'],
    'unknown_code': ['Code inconnu', 'رمز غير معروف', 'Unknown code'],
    'tap_to_simulate': [
      'MVP : touchez le cadre pour simuler un scan',
      'تجريبي: المس الإطار لمحاكاة المسح',
      'MVP: tap the frame to simulate a scan'
    ],
    'add_short': ['Client', 'زبون', 'Client'],
    'avg_wait': ['Attente moyenne', 'متوسط الانتظار', 'Avg wait'],
    'pace': ['Rythme actuel', 'الوتيرة', 'Current pace'],
    'pace_normal': ['Performance normale', 'أداء عادي', 'Normal performance'],
    'current_ticket': ['Ticket en cours', 'التذكرة الحالية', 'Current ticket'],
    'line_active': ['File active', 'الطابور نشط', 'Line active'],
    'nobody_called': ['Aucun client appelé', 'لم تتم مناداة أحد', 'No client called'],
    'mark_served': ['Marquer servi', 'تمت الخدمة', 'Mark served'],
    'next_client': ['Prochain client', 'الزبون التالي', 'Next client'],
    'line_done': ['File terminée', 'انتهى الطابور', 'Line finished'],
    'everyone_served': ['Tout le monde a été servi', 'تمت خدمة الجميع', 'Everyone has been served'],
    'arrival': ['Arrivée', 'الوصول', 'Arrival'],
    'on_the_way': ['En route', 'في الطريق', 'On the way'],
    'normal': ['Normale', 'عادية', 'Normal'],
    'channel': ['Canal', 'القناة', 'Channel'],
    'call': ['Appeler', 'نداء', 'Call'],
    'waiting_line': ['File d\'attente', 'الطابور', 'Waiting line'],
    'realtime': ['Mise à jour en temps réel', 'تحديث مباشر', 'Real-time updates'],
    'crowd_today': ['Affluence prévue aujourd\'hui', 'الازدحام المتوقع اليوم', 'Expected crowd today'],
    'rush_body_provider': [
      'Du 18 au 22 du mois et le samedi, prévoyez plus de guichets ouverts.',
      'من 18 إلى 22 من الشهر ويوم السبت، افتح شبابيك إضافية.',
      'From the 18th to the 22nd and on Saturdays, open more counters.'
    ],
    'entrance_qr': ['QR code d\'entrée', 'رمز QR للمدخل', 'Entrance QR code'],
    'entrance_qr_desc': [
      'Affichez-le à l\'entrée : les clients le scannent pour rejoindre la file.',
      'اعرضه عند المدخل: يمسحه الزبائن للانضمام إلى الطابور.',
      'Display it at the entrance: clients scan it to join the line.'
    ],
    'demo_desc_provider': [
      'Simule l\'arrivée de nouveaux clients. Votre file avance seulement quand vous appelez.',
      'محاكاة وصول زبائن جدد. طابورك يتقدم فقط عند النداء.',
      'Simulates new clients arriving. Your line only moves when you call.'
    ],

    // ---- Supabase + local preferences ----
    'err_network': [
      'Connexion au serveur impossible. Vérifiez votre internet.',
      'تعذر الاتصال بالخادم. تحقق من الإنترنت.',
      'Can\'t reach the server. Check your internet.'
    ],
    'appearance': ['Apparence', 'المظهر', 'Appearance'],
    'theme_system': ['Automatique (système)', 'تلقائي (النظام)', 'Automatic (system)'],
    'theme_light': ['Mode clair', 'الوضع الفاتح', 'Light mode'],
    'theme_dark': ['Mode sombre', 'الوضع الداكن', 'Dark mode'],
    'preferences_local': [
      'Préférences (enregistrées sur ce téléphone)',
      'التفضيلات (محفوظة على هذا الهاتف)',
      'Preferences (saved on this phone)'
    ],
    'connecting': ['Connexion…', 'جارٍ الاتصال…', 'Connecting…'],
    'connecting_desc': ['Chargement des files depuis Supabase', 'تحميل الطوابير من Supabase', 'Loading lines from Supabase'],
    'online_db': ['Connecté à la base Dalti', 'متصل بقاعدة دالتي', 'Connected to the Dalti database'],
    'online_db_desc': ['Supabase · mises à jour en temps réel', 'Supabase · تحديث مباشر', 'Supabase · real-time updates'],
    'offline_mode': ['Mode hors ligne', 'وضع عدم الاتصال', 'Offline mode'],
    'offline_mode_desc': ['Données de démonstration sur le téléphone', 'بيانات تجريبية على الهاتف', 'Demo data on the phone'],
    'retry': ['Réessayer', 'إعادة المحاولة', 'Retry'],
  };
}
