import 'package:get/get.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': {
          // Welcome Screen
          'welcome_title': 'Welcome to EduBridge',
          'welcome_subtitle': 'Your bridge to professional growth.\nConnect skills with real opportunities.',
          'login': 'Login',
          'signup': 'Sign Up',
          'select_your_role': 'Select Your Role',
          'join_as': 'Choose how you want to join EduBridge',
          'i_am_student': 'I am a Student',
          'i_am_company': 'I am a Company',
          'i_am_instructor': 'I am an Instructor',

          // Common
          'create_account': 'Create Account',
          'email': 'Email',
          'password': 'Password',
          'full_name': 'Full Name',
          'first_name': 'First Name',
          'father_name': "Father's Name",
          'last_name': 'Last Name',
          'required_field': 'Required',
          'invalid_email': 'Invalid email',
          'password_too_short': 'Min 6 characters',
          
          // Login Screen
          'login_to_continue': 'Login to continue',
          'forgot_password': 'Forgot Password?',
          'dont_have_account': "Don't have an account? ",
          'register_now': 'Register Now',
          'login_failed': 'Login Failed',
          'invalid_role_selected': 'Invalid role selected for this account',
          'invalid_credentials': 'Invalid email or password.',
          'unexpected_error': 'An unexpected error occurred.',

          // Student Home Screen
          'welcome_back': 'Welcome back,',
          'applied': 'Applied',
          'in_review': 'In Review',
          'accepted': 'Accepted',
          'featured_opportunities': 'Featured Opportunities',
          'see_all': 'See All',
          'view_details': 'View Details',
          'settings': 'Settings',
          'theme': 'Theme',
          'language': 'Language',
          'no_opportunities': 'No featured opportunities available',
          'font_size': 'Font Size',
          'logout': 'Logout',

          // Bottom Navigation
          'home': 'Home',
          'opportunities': 'Opportunities',
          'applications': 'Applications',
          'profile': 'Profile',

          // Opportunities Screen
          'search_opportunities': 'Search opportunities...',
          'opportunities_found': 'Opportunities Found',

          // Student Signup
          'student_registration': 'Student Registration',
          'university_id': 'University ID',
          'major': 'Major',
          'gpa': 'GPA',
          'phone_number': 'Phone Number',

          // Company Signup
          'company_registration': 'Company Registration',
          'company_name': 'Company Name',
          'registration_number': 'Registration Number',
          'city': 'City',
          'sector': 'Sector',
          'create_company_account': 'Create Company Account',

          // Instructor Signup
          'instructor_registration': 'Instructor Registration',
          'university_faculty': 'University / Faculty',
          'academic_id': 'Academic ID',

          // Regions (English)
          'Riyadh': 'Riyadh',
          'Makkah': 'Makkah',
          'Eastern': 'Eastern Province',
          'Asir': 'Asir',
          'Madinah': 'Al Madinah',
          'Tabuk': 'Tabuk',
          'Qassim': 'Al Qassim',
          'Hail': 'Hail',
          'Jazan': 'Jazan',
          'Najran': 'Najran',
          'Al Baha': 'Al Baha',
          'Northern Borders': 'Northern Borders',
          'Al Jouf': 'Al Jouf',

          // Fields and Types (English)
          'Computer Science & IT': 'Computer Science & IT',
          'Business & Administration': 'Business & Administration',
          'Engineering & Architecture': 'Engineering & Architecture',
          'Health Sciences': 'Health Sciences',
          'Humanities & Arts': 'Humanities & Arts',
          'Sciences': 'Sciences',
          'Summer Internship': 'Summer Internship',
          'Cooperative Training': 'Cooperative Training',

          // Filter Titles (English)
          'filter': 'Filter',
          'region': 'Region',
          'field': 'Major / Field',
          'type': 'Training Type',
          'apply': 'Apply',
          'clear': 'Clear',

          // Applications Screen
          'applied_for': 'Applied for',
          'applied_on': 'Applied on',
          'not_specified': 'Not specified',
          'unknown_student': 'Unknown Student',
          'accept': 'Accept',
          'reject': 'Reject',
          'tab_all': 'All',
          'tab_submitted': 'Submitted',
          'tab_in_review': 'In Review',
          'tab_accepted': 'Accepted',
          'tab_rejected': 'Rejected',
          'no_applications_yet': 'No applications yet',
          'start_applying_desc': 'Start applying to opportunities to see them here',
          'status': 'Status',
          'Pending': 'In Review',
          'Accepted': 'Accepted',
          'Rejected': 'Rejected',
          'Deleted': 'Canceled',
          'Completed': 'Completed',
          'Reviewed': 'Reviewed',
          'completed_tab': 'Completed',
          'قيد المراجعة': 'In Review',
          'مقبول': 'Accepted',
          'مرفوض': 'Rejected',
          'ملغية': 'Canceled',

          // Opportunity Details
          'opportunity_details': 'Opportunity Details',
          'description': 'Description',
          'requirements': 'Requirements',
          'apply_now': 'Apply Now',
          'application_successful': 'Application submitted successfully!',
          
          // Company Screens
          'dashboard_overview': 'Here is your dashboard overview',
          'overview': 'Overview',
          'active_opportunities': 'Active Opportunities',
          'pending_applicants': 'Pending Applicants',
          'current_students': 'Current Students',
          'student_management': 'Student Management',
          'applicants': 'Applicants',
          'broadcast_message': 'Broadcast Message',
          'no_students_found': 'No students found',
          'company_details': 'Company Details',
          'app_settings': 'App Settings',
          'edit_profile': 'Edit Profile',
          'active_status': 'Active Status',
          'post_new_opportunity': 'Post New Opportunity',
          'title': 'Title',
          'opportunity_title': 'Opportunity Title',
          'location': 'Location',
          'duration': 'Duration (Months)',
          'salary': 'Salary / Stipend',
          
          // Missing Localizations
          'chat': 'Chat',
          'linkedin_profile': 'LinkedIn Profile',
          'cv_link': 'CV Link',
          'about': 'About',
          'skills': 'Skills',
          'messages': 'Messages',
          'companies': 'Companies',
          'instructors': 'Instructors',
          'no_messages_yet': 'No messages yet. Start a conversation!',
          
          // Reviews & Completion
          'complete_internship': 'Complete Internship',
          'rate_company': 'Rate Company',
          'write_review': 'Write your review here...',
          'reviewed': 'Reviewed',
          'cancel': 'Cancel',
          'submit': 'Submit',
        },
        'ar_SA': {
          // Welcome Screen
          'welcome_title': 'أهلاً بك في EduBridge',
          'welcome_subtitle': 'بوابتك للنمو المهني.\nاربط مهاراتك بفرص حقيقية.',
          'login': 'تسجيل الدخول',
          'signup': 'إنشاء حساب',
          'select_your_role': 'اختر دورك',
          'join_as': 'اختر كيف تريد الانضمام إلى EduBridge',
          'i_am_student': 'أنا طالب',
          'i_am_company': 'أنا شركة',
          'i_am_instructor': 'أنا مشرف أكاديمي',

          // Common
          'create_account': 'إنشاء حساب',
          'email': 'البريد الإلكتروني',
          'password': 'كلمة المرور',
          'full_name': 'الاسم الكامل',
          'first_name': 'الاسم الأول',
          'father_name': 'اسم الأب',
          'last_name': 'العائلة',
          'required_field': 'مطلوب',
          'invalid_email': 'بريد إلكتروني غير صالح',
          'password_too_short': '6 أحرف على الأقل',
          
          // Login Screen
          'login_to_continue': 'سجل دخولك للمتابعة',
          'forgot_password': 'نسيت كلمة المرور؟',
          'dont_have_account': 'ليس لديك حساب؟ ',
          'register_now': 'سجل الآن',
          'login_failed': 'فشل تسجيل الدخول',
          'invalid_role_selected': 'الدور المختار غير صحيح لهذا الحساب',
          'invalid_credentials': 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
          'unexpected_error': 'حدث خطأ غير متوقع.',

          // Student Home Screen
          'welcome_back': 'أهلاً بعودتك،',
          'applied': 'التقديمات',
          'in_review': 'قيد المراجعة',
          'accepted': 'المقبولة',
          'featured_opportunities': 'فرص مميزة',
          'see_all': 'عرض الكل',
          'view_details': 'عرض التفاصيل',
          'settings': 'الإعدادات',
          'theme': 'المظهر',
          'language': 'اللغة',
          'no_opportunities': 'لا توجد فرص مميزة متاحة حالياً',
          'font_size': 'حجم الخط',
          'logout': 'تسجيل الخروج',

          // Bottom Navigation
          'home': 'الرئيسية',
          'opportunities': 'الفرص',
          'applications': 'الطلبات',
          'profile': 'الملف الشخصي',

          // Opportunities Screen
          'search_opportunities': 'البحث عن فرص...',
          'opportunities_found': 'فرص متاحة',

          // Student Signup
          'student_registration': 'تسجيل طالب',
          'university_id': 'الرقم الجامعي',
          'major': 'التخصص',
          'gpa': 'المعدل التراكمي',
          'phone_number': 'رقم الجوال',

          // Company Signup
          'company_registration': 'تسجيل شركة',
          'company_name': 'اسم الشركة',
          'registration_number': 'رقم السجل التجاري',
          'city': 'المدينة',
          'sector': 'القطاع',
          'create_company_account': 'إنشاء حساب شركة',

          // Instructor Signup
          'instructor_registration': 'تسجيل مشرف',
          'university_faculty': 'الجامعة / الكلية',
          'academic_id': 'الرقم الأكاديمي',

          // المناطق
          'Riyadh': 'الرياض',
          'Makkah': 'مكة المكرمة',
          'Eastern': 'المنطقة الشرقية',
          'Asir': 'عسير',
          'Madinah': 'المدينة المنورة',
          'Tabuk': 'تبوك',
          'Qassim': 'القصيم',
          'Hail': 'حائل',
          'Jazan': 'جازان',
          'Najran': 'نجران',
          'Al Baha': 'الباحة',
          'Northern Borders': 'الحدود الشمالية',
          'Al Jouf': 'الجوف',

          // التخصصات وأنواع التدريب
          'Computer Science & IT': 'علوم الحاسب وتقنية المعلومات',
          'Business & Administration': 'الأعمال والإدارة',
          'Engineering & Architecture': 'الهندسة والعمارة',
          'Health Sciences': 'العلوم الصحية',
          'Humanities & Arts': 'العلوم الإنسانية والفنون',
          'Sciences': 'العلوم الأساسية والتطبيقية',
          'Summer Internship': 'تدريب صيفي',
          'Cooperative Training': 'تدريب تعاوني',
          
          // عناوين الفلتر
          'filter': 'تصفية النتائج',
          'region': 'المنطقة',
          'field': 'المجال / التخصص',
          'type': 'نوع التدريب',
          'apply': 'تطبيق',
          'clear': 'مسح',

          // Applications Screen
          'applied_for': 'مقدم على',
          'applied_on': 'تاريخ التقديم',
          'not_specified': 'غير محدد',
          'unknown_student': 'طالب غير معروف',
          'accept': 'قبول',
          'reject': 'رفض',
          'tab_all': 'الكل',
          'tab_submitted': 'مقدم',
          'tab_in_review': 'قيد المراجعة',
          'tab_accepted': 'مقبول',
          'tab_rejected': 'مرفوض',
          'no_applications_yet': 'لا توجد طلبات حتى الآن',
          'start_applying_desc': 'ابدأ التقديم على الفرص لتظهر طلباتك هنا',
          'status': 'الحالة',
          'Pending': 'قيد المراجعة',
          'Accepted': 'مقبول',
          'Rejected': 'مرفوض',
          'Deleted': 'ملغية',
          'Completed': 'منتهي',
          'Reviewed': 'تم التقييم',
          'completed_tab': 'منتهي',
          'قيد المراجعة': 'قيد المراجعة',
          'مقبول': 'مقبول',
          'مرفوض': 'مرفوض',
          'ملغية': 'ملغية',

          // Opportunity Details
          'opportunity_details': 'تفاصيل الفرصة',
          'description': 'الوصف',
          'requirements': 'المتطلبات',
          'apply_now': 'تقديم الآن',
          'application_successful': 'تم تقديم الطلب بنجاح!',

          // Company Screens
          'dashboard_overview': 'إليك نظرة عامة على لوحة القيادة',
          'overview': 'نظرة عامة',
          'active_opportunities': 'الفرص الفعالة',
          'pending_applicants': 'المتقدمين قيد الانتظار',
          'current_students': 'الطلاب الحاليين',
          'student_management': 'إدارة الطلاب',
          'applicants': 'المتقدمين',
          'broadcast_message': 'إرسال رسالة جماعية',
          'no_students_found': 'لا يوجد طلاب حتى الآن',
          'company_details': 'تفاصيل الشركة',
          'app_settings': 'إعدادات التطبيق',
          'edit_profile': 'تعديل الملف الشخصي',
          'active_status': 'حالة التفعيل',
          'post_new_opportunity': 'نشر فرصة جديدة',
          'title': 'العنوان',
          'opportunity_title': 'عنوان الفرصة',
          'location': 'الموقع',
          'duration': 'المدة (بالأشهر)',
          'salary': 'الراتب / المكافأة',
          
          // Missing Localizations
          'chat': 'المحادثات',
          'linkedin_profile': 'حساب لينكد إن',
          'cv_link': 'رابط السيرة الذاتية',
          'about': 'النبذة',
          'skills': 'المهارات',
          'messages': 'الرسائل',
          'companies': 'الشركات',
          'instructors': 'المشرفين',
          'no_messages_yet': 'لا توجد رسائل حتى الآن. ابدأ المحادثة!',

          // Reviews & Completion
          'complete_internship': 'إكمال التدريب',
          'rate_company': 'تقييم الشركة',
          'write_review': 'اكتب تقييمك هنا...',
          'reviewed': 'تم التقييم',
          'cancel': 'إلغاء',
          'submit': 'إرسال',
        }
      };
}