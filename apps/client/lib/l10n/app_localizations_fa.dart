// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appName => 'مغز دوم';

  @override
  String get projectsByArea => 'پروژه‌ها بر اساس حوزه';

  @override
  String get welcomeTitle => 'به مغز دوم خوش آمدید';

  @override
  String get welcomeDescription =>
      'خانه‌ای آرام برای همه کارهایی که در دست دارید؛ سامان‌یافته در حوزه‌ها و پروژه‌ها.';

  @override
  String get areasInfoTitle => 'حوزه‌ها';

  @override
  String get areasInfoDescription =>
      'بخش‌های کلی زندگی شما، مانند کار، سلامت یا سفر.';

  @override
  String get projectsInfoTitle => 'پروژه‌ها';

  @override
  String get projectsInfoDescription =>
      'هدف‌هایی درون یک حوزه، همراه با کارها، یادداشت‌ها و رویدادهایشان.';

  @override
  String get createFirstArea => 'اولین حوزه خود را بسازید';

  @override
  String get startByCreatingArea => 'با ساختن اولین حوزه خود شروع کنید.';

  @override
  String get projects => 'پروژه‌ها';

  @override
  String get upcoming => 'پیش رو';

  @override
  String get inbox => 'صندوق ورودی';

  @override
  String get calendar => 'تقویم';

  @override
  String get tasks => 'کارها';

  @override
  String get notes => 'یادداشت‌ها';

  @override
  String get newNote => 'یادداشت جدید';

  @override
  String get editNote => 'ویرایش یادداشت';

  @override
  String get notePlaceholder => 'چیزی بنویسید...';

  @override
  String get noteTitleRequired =>
      'پیش از ذخیره، متنی بنویسید یا عکسی اضافه کنید.';

  @override
  String get noNotesInProject => 'یادداشتی در این پروژه نیست';

  @override
  String get noInboxNotes => 'هنوز یادداشتی در صندوق ورودی نیست.';

  @override
  String get discardNoteTitle => 'تغییرات کنار گذاشته شود؟';

  @override
  String get discardNoteMessage => 'یادداشت شما تغییرات ذخیره‌نشده دارد.';

  @override
  String get keepEditing => 'ادامهٔ ویرایش';

  @override
  String get discardChanges => 'کنار گذاشتن';

  @override
  String get noteDraft => 'پیش‌نویس';

  @override
  String get photoLibrary => 'گالری عکس';

  @override
  String get takePhoto => 'گرفتن عکس';

  @override
  String get formatText => 'قالب‌بندی متن';

  @override
  String get photoNote => 'یادداشت تصویری';

  @override
  String get attachmentFailed =>
      'افزودن تصویر انجام نشد. در دسترس بودن آن را بررسی و دوباره تلاش کنید.';

  @override
  String get fileImportFailed =>
      'افزودن فایل انجام نشد. در دسترس بودن آن را بررسی و دوباره تلاش کنید.';

  @override
  String get uploadFiles => 'بارگذاری فایل‌ها';

  @override
  String get useCamera => 'استفاده از دوربین';

  @override
  String get choosePhotos => 'انتخاب از عکس‌ها';

  @override
  String get deviceFiles => 'فایل‌ها';

  @override
  String get pdfsAndDocuments => 'پی‌دی‌اف و سند';

  @override
  String get newFile => 'فایل جدید';

  @override
  String get addLink => 'افزودن پیوند';

  @override
  String get editLink => 'ویرایش پیوند';

  @override
  String get linkUrl => 'نشانی اینترنتی';

  @override
  String get pasteUrlHere => 'نشانی اینترنتی را جای‌گذاری کنید';

  @override
  String get paste => 'جای‌گذاری';

  @override
  String get titleOptional => 'عنوان (اختیاری)';

  @override
  String get descriptionOptional => 'توضیحات (اختیاری)';

  @override
  String get linkPreviewOptional =>
      'پیش‌نمایش اختیاری است و به وب‌سایت بستگی دارد.';

  @override
  String get linkPreviewReady => 'اطلاعات پیش‌نمایش وب‌سایت در دسترس است.';

  @override
  String get retryPreview => 'تلاش دوباره برای پیش‌نمایش';

  @override
  String get loading => 'در حال بارگذاری…';

  @override
  String get itemMoved => 'منتقل شد';

  @override
  String get invalidLinkUrl => 'یک نشانی معتبر با http یا https وارد کنید.';

  @override
  String get copyUrl => 'کپی نشانی';

  @override
  String get linkCopied => 'نشانی کپی شد';

  @override
  String get linkOpenFailed => 'باز کردن این پیوند انجام نشد.';

  @override
  String get linkDeleted => 'پیوند حذف شد';

  @override
  String deleteLinkConfirmation(String title) {
    return 'پیوند «$title» حذف شود؟';
  }

  @override
  String get fileUnavailable => 'این فایل در این دستگاه در دسترس نیست.';

  @override
  String get saveACopy => 'ذخیره یک نسخه';

  @override
  String get renameFile => 'تغییر نام فایل';

  @override
  String get fileName => 'نام فایل';

  @override
  String get folder => 'پوشه';

  @override
  String get taskFolderInboxHint =>
      'برای تعیین پوشه، این کار را به یک پروژه منتقل کنید.';

  @override
  String taskFolderInherited(String folder) {
    return '$folder (از کار اصلی)';
  }

  @override
  String taskFolderSeries(String folder) {
    return '$folder. برای تغییر پوشه، کل مجموعه را ویرایش کنید.';
  }

  @override
  String get selectFolder => 'انتخاب پوشه';

  @override
  String get projectRoot => 'ریشهٔ پروژه';

  @override
  String get unsorted => 'دسته‌بندی‌نشده';

  @override
  String get straightIntoProject => 'مستقیماً در پروژه';

  @override
  String get newFolder => 'پوشهٔ جدید';

  @override
  String get manageFolders => 'مدیریت پوشه‌ها';

  @override
  String get noProjectFolders => 'هنوز پوشه‌ای نیست';

  @override
  String get exportProject => 'خروجی از پروژه';

  @override
  String get exportProjectDescription =>
      'پوشه‌ها و محتوا را برای ذخیره در یک فایل ZIP خوانا و آفلاین انتخاب کنید.';

  @override
  String get exportFolderSelection => 'پوشه‌های خروجی';

  @override
  String get exportSelectAll => 'انتخاب همه';

  @override
  String get exportClearSelection => 'پاک کردن انتخاب';

  @override
  String get exportUnfiledItems => 'موارد دسته‌بندی‌نشده';

  @override
  String get exportTasksToInclude => 'وظایف برای خروجی';

  @override
  String get exportChooseTasksIndividually => 'انتخاب جداگانه وظایف';

  @override
  String get exportContentTypes => 'نوع محتوا';

  @override
  String get exportIncludeRelated => 'افزودن محتوای مرتبط با کارهای انتخاب‌شده';

  @override
  String get exportIncludeRelatedDescription =>
      'موارد مرتبط، حتی اگر جای دیگری ذخیره شده باشند، فقط یک بار افزوده می‌شوند.';

  @override
  String get exportIncludeCompleted => 'افزودن کارهای انجام‌شده و ردشده';

  @override
  String get exportProjectAction => 'خروجی ZIP';

  @override
  String get exportProjectBusy => 'در حال آماده‌سازی خروجی…';

  @override
  String get saveProjectExport => 'ذخیرهٔ خروجی پروژه';

  @override
  String get projectExported => 'خروجی پروژه ذخیره شد.';

  @override
  String get projectExportFailed => 'ذخیرهٔ خروجی پروژه انجام نشد.';

  @override
  String get projectExportMissingFiles =>
      'بعضی فایل‌های انتخاب‌شده در حافظهٔ محلی نیستند. خروجی ذخیره نشد.';

  @override
  String get projectExportNoFolders => 'این پروژه پوشه‌ای ندارد.';

  @override
  String get exportedOn => 'تاریخ خروجی';

  @override
  String get exportLocation => 'محل ذخیره';

  @override
  String get exportRelatedContent => 'محتوای مرتبط';

  @override
  String get exportDraft => 'پیش‌نویس';

  @override
  String get folderName => 'نام پوشه';

  @override
  String get renameFolder => 'تغییر نام پوشه';

  @override
  String get folderNameConflict => 'نامی وارد کنید که در این سطح تکراری نباشد.';

  @override
  String get addSubfolder => 'افزودن زیرپوشه';

  @override
  String get moveFolder => 'انتقال پوشه';

  @override
  String get deleteFolder => 'حذف پوشه';

  @override
  String deleteFolderMoveContents(String name) {
    return 'پوشهٔ «$name» حذف شود؟ کارها و زیرپوشه‌های آن منتقل می‌شوند.';
  }

  @override
  String get moveToParentFolder => 'انتقال محتوا به پوشهٔ والد';

  @override
  String get moveToProjectRoot => 'انتقال محتوا به ریشهٔ پروژه';

  @override
  String get folderDeleted => 'پوشه حذف شد و محتوای آن منتقل شد.';

  @override
  String get folderClearedOnMove =>
      'تخصیص پوشه پاک می‌شود، چون پروژهٔ مقصد پوشه‌های متفاوتی دارد.';

  @override
  String get folderMoveConflict => 'در مقصد پوشه‌ای با همین نام وجود دارد.';

  @override
  String folderTaskCount(int count) {
    return '$count کار';
  }

  @override
  String get selectTags => 'انتخاب برچسب‌ها';

  @override
  String get tags => 'برچسب‌ها';

  @override
  String get projectTags => 'برچسب‌های پروژه';

  @override
  String get globalTags => 'برچسب‌های عمومی';

  @override
  String get createProjectTag => 'ایجاد برچسب پروژه';

  @override
  String get createGlobalTag => 'ایجاد برچسب عمومی';

  @override
  String get tagName => 'نام برچسب';

  @override
  String get renameTag => 'تغییر نام برچسب';

  @override
  String get mergeTag => 'ادغام برچسب';

  @override
  String get deleteTag => 'حذف برچسب';

  @override
  String get chooseTagToMerge => 'برچسب مقصد برای ادغام را انتخاب کنید';

  @override
  String get projectTagMoveExplanation =>
      'این مورد برچسب‌هایی از پروژهٔ فعلی دارد. برای پروژهٔ جدید مشخص کنید با آن‌ها چه شود.';

  @override
  String get convertProjectTags => 'تبدیل به برچسب عمومی';

  @override
  String get removeProjectTags => 'حذف برچسب‌های پروژه';

  @override
  String get tagSaveFailed =>
      'ذخیرهٔ برچسب انجام نشد. نام آن را بررسی و دوباره تلاش کنید.';

  @override
  String get relatedContent => 'محتوای مرتبط';

  @override
  String get all => 'همه';

  @override
  String get linkExisting => 'پیوند به مورد موجود';

  @override
  String get createAndLink => 'ایجاد و پیوند';

  @override
  String get noRelatedItems => 'هنوز مورد مرتبطی نیست.';

  @override
  String get searchRelatedItems => 'جستجوی موارد';

  @override
  String get removeRelationship => 'حذف پیوند';

  @override
  String get linkItems => 'پیوند موارد';

  @override
  String deleteTagConfirmation(String name) {
    return 'برچسب «$name» حذف شود؟ محتوا حفظ می‌شود و فقط این برچسب برداشته خواهد شد.';
  }

  @override
  String get fileRenamed => 'نام فایل تغییر کرد';

  @override
  String get fileDeleted => 'فایل حذف شد';

  @override
  String get moreActions => 'گزینه‌های بیشتر';

  @override
  String deleteFileConfirmation(String name) {
    return 'فایل $name حذف شود؟ داده‌های ذخیره‌شده و تصویرهای آن در یادداشت‌ها حذف می‌شوند. یادداشت‌هایی که محتوای دیگری ندارند نیز حذف می‌شوند.';
  }

  @override
  String fileStoredLocally(String size) {
    return '$size به‌صورت محلی ذخیره شده';
  }

  @override
  String get noInboxFiles => 'هنوز فایلی در صندوق ورودی نیست.';

  @override
  String get noInboxLinks => 'هنوز پیوندی در صندوق ورودی نیست.';

  @override
  String get moveToLocation => 'انتقال به...';

  @override
  String get move => 'انتقال';

  @override
  String get inboxLocation => 'صندوق ورودی';

  @override
  String get files => 'فایل‌ها';

  @override
  String get links => 'پیوندها';

  @override
  String get unsortedProjects => 'پروژه‌های دسته‌بندی‌نشده';

  @override
  String newProjectInArea(String areaName) {
    return 'پروژه جدید در حوزه $areaName';
  }

  @override
  String get noProjects => 'هنوز پروژه‌ای ندارید';

  @override
  String get createFirstProject =>
      'برای سامان دادن به کارهای مهم، یک پروژه بسازید.';

  @override
  String get addProject => 'افزودن پروژه';

  @override
  String get newProject => 'پروژه جدید';

  @override
  String get editProject => 'ویرایش پروژه';

  @override
  String get newArea => 'حوزه جدید';

  @override
  String get editArea => 'ویرایش حوزه';

  @override
  String get project => 'پروژه';

  @override
  String get area => 'حوزه';

  @override
  String get noArea => 'بدون حوزه';

  @override
  String get projectName => 'نام پروژه';

  @override
  String get areaName => 'نام حوزه';

  @override
  String get projectTypes => 'نوع پروژه';

  @override
  String get general => 'عمومی';

  @override
  String get trip => 'سفر';

  @override
  String get journal => 'روزنگار';

  @override
  String get generalDescription => 'ساختاری انعطاف‌پذیر برای هر چیز';

  @override
  String get tripDescription => 'برنامه‌ریزی و ثبت سفر';

  @override
  String get tripDetails => 'جزئیات سفر';

  @override
  String get destination => 'مقصد';

  @override
  String get startDate => 'تاریخ شروع';

  @override
  String get endDate => 'تاریخ پایان';

  @override
  String get tripDateRangeInvalid =>
      'تاریخ پایان باید در همان روز یا پس از تاریخ شروع باشد.';

  @override
  String tripStartsIn(int count) {
    return 'شروع سفر تا $count روز دیگر';
  }

  @override
  String get tripStartsToday => 'سفر امروز شروع می‌شود';

  @override
  String get tripInProgress => 'سفر در جریان است';

  @override
  String get tripEnded => 'سفر پایان یافته است';

  @override
  String get tripDatesNotSet => 'تاریخ‌های سفر را در ویرایش پروژه وارد کنید.';

  @override
  String get places => 'مکان‌ها';

  @override
  String get addPlace => 'افزودن مکان';

  @override
  String get placeName => 'نام مکان';

  @override
  String get address => 'نشانی';

  @override
  String get mapUrl => 'پیوند نقشه';

  @override
  String get latitude => 'عرض جغرافیایی';

  @override
  String get longitude => 'طول جغرافیایی';

  @override
  String get placeNotes => 'یادداشت‌ها';

  @override
  String get noPlacesYet =>
      'هنوز مکانی اضافه نشده است. یک مکان به این سفر اضافه کنید.';

  @override
  String get invalidMapUrl =>
      'یک پیوند معتبر HTTP یا HTTPS برای نقشه وارد کنید.';

  @override
  String get invalidCoordinates =>
      'عرض و طول جغرافیایی معتبر را با هم وارد کنید.';

  @override
  String get expandSection => 'باز کردن بخش';

  @override
  String get collapseSection => 'بستن بخش';

  @override
  String get itinerary => 'برنامهٔ سفر';

  @override
  String get addToItinerary => 'افزودن به برنامهٔ سفر';

  @override
  String get noItineraryItems =>
      'هنوز موردی در برنامهٔ سفر نیست. کارها، رویدادها، مکان‌ها یا یادداشت‌ها را به روز سفر اضافه کنید.';

  @override
  String get chooseItineraryItem => 'انتخاب مورد';

  @override
  String get itineraryDate => 'روز سفر';

  @override
  String get noItineraryCandidates =>
      'هنوز کار، رویداد، مکان یا یادداشتی برای افزودن به این سفر ندارید.';

  @override
  String get removeFromItinerary => 'حذف از برنامهٔ سفر';

  @override
  String removeItineraryItemConfirmation(String item) {
    return '«$item» از این روز سفر حذف شود؟ مورد اصلی در سفر باقی می‌ماند.';
  }

  @override
  String get itineraryAlreadyAdded =>
      'این مورد از قبل در این روز سفر قرار دارد.';

  @override
  String get journalDescription => 'ثبت روزهای گذشته';

  @override
  String get schedule => 'زمان‌بندی';

  @override
  String get status => 'وضعیت';

  @override
  String get idea => 'ایده';

  @override
  String get planned => 'برنامه‌ریزی‌شده';

  @override
  String get inProgress => 'در حال انجام';

  @override
  String get completed => 'تکمیل‌شده';

  @override
  String get cancelled => 'لغوشده';

  @override
  String get dueDate => 'تاریخ سررسید';

  @override
  String get select => 'انتخاب';

  @override
  String get appearance => 'ظاهر';

  @override
  String get icon => 'آیکون';

  @override
  String get color => 'رنگ';

  @override
  String get shade => 'سایه‌رنگ';

  @override
  String get save => 'ذخیره';

  @override
  String get cancel => 'انصراف';

  @override
  String get delete => 'حذف';

  @override
  String get deleteArea => 'حذف حوزه';

  @override
  String get deleteAreaMessage => 'پروژه‌های این حوزه مستقل می‌شوند.';

  @override
  String get edit => 'ویرایش';

  @override
  String get moveToArea => 'انتقال به حوزه';

  @override
  String get archive => 'بایگانی';

  @override
  String get restore => 'بازگردانی';

  @override
  String get archivedProjects => 'پروژه‌های بایگانی‌شده';

  @override
  String get noArchivedProjects => 'پروژه بایگانی‌شده‌ای نیست';

  @override
  String get projectDeleteConfirmTitle => 'پروژه برای همیشه حذف شود؟';

  @override
  String projectDeleteConfirmMessage(
    String projectName,
    int taskCount,
    int noteCount,
    int fileCount,
    int linkCount,
    int eventCount,
    int placeCount,
  ) {
    return 'پروژهٔ «$projectName» و محتوای آن برای همیشه حذف می‌شود. کارها: $taskCount؛ یادداشت‌ها و پیش‌نویس‌ها: $noteCount؛ فایل‌ها: $fileCount؛ پیوندها: $linkCount؛ رویدادها: $eventCount؛ مکان‌ها: $placeCount. موارد خارج از این پروژه باقی می‌مانند، اما پیوندشان به این پروژه حذف می‌شود. این کار بازگشت‌پذیر نیست.';
  }

  @override
  String get projectDeleteBackupFirst => 'ابتدا پشتیبان‌گیری';

  @override
  String get projectDeletePermanently => 'حذف برای همیشه';

  @override
  String get projectDeletedFileCleanupFailed =>
      'پروژه حذف شد، اما پاک‌کردن بعضی از فایل‌های محلی کامل نشد.';

  @override
  String get moveUp => 'انتقال به بالا';

  @override
  String get moveDown => 'انتقال به پایین';

  @override
  String get noTasks => 'هنوز کاری نیست';

  @override
  String get noTasksInProject => 'کاری در این پروژه نیست';

  @override
  String get noUnsortedTasks => 'کاری بیرون از پوشه‌ها نیست';

  @override
  String get noTasksInFolder => 'کاری در این پوشه نیست';

  @override
  String get noInboxTasks => 'هنوز کاری در صندوق ورودی نیست.';

  @override
  String get noFilesInProject => 'فایلی در این پروژه نیست';

  @override
  String get noLinksInProject => 'پیوندی در این پروژه نیست';

  @override
  String get newTask => 'کار جدید';

  @override
  String get createAndAddDetails => 'ایجاد و افزودن جزئیات';

  @override
  String get sortTasks => 'مرتب‌سازی کارها';

  @override
  String get taskTitleHint => 'چه کاری باید انجام شود؟';

  @override
  String get newEvent => 'رویداد جدید';

  @override
  String get events => 'رویدادها';

  @override
  String get dayView => 'روز';

  @override
  String get threeDayView => '۳ روزه';

  @override
  String get weekView => 'هفته';

  @override
  String get monthView => 'ماه';

  @override
  String get goToNow => 'رفتن به اکنون';

  @override
  String get calendarView => 'نمای تقویم';

  @override
  String get eventTitleHint => 'چه اتفاقی می‌افتد؟';

  @override
  String get eventDescriptionHint => 'توضیحی اضافه کنید...';

  @override
  String get allDay => 'تمام‌روز';

  @override
  String get starts => 'شروع';

  @override
  String get ends => 'پایان';

  @override
  String get eventEndBeforeStart =>
      'زمان پایان رویداد باید بعد از زمان شروع باشد.';

  @override
  String get chooseProject => 'انتخاب پروژه';

  @override
  String get eventSaved => 'رویداد ذخیره شد';

  @override
  String get selectEventDate => 'انتخاب تاریخ';

  @override
  String get taskDescriptionHint => 'افزودن توضیح...';

  @override
  String get taskStatusToDo => 'برای انجام';

  @override
  String get taskStatusDone => 'انجام‌شده';

  @override
  String get taskStatusSkipped => 'ردشده';

  @override
  String get priority => 'اولویت';

  @override
  String get priorityNone => 'بدون اولویت';

  @override
  String get priorityLow => 'کم';

  @override
  String get priorityMedium => 'متوسط';

  @override
  String get priorityHigh => 'زیاد';

  @override
  String get taskDate => 'تاریخ';

  @override
  String get taskTime => 'زمان';

  @override
  String get clearDate => 'پاک کردن تاریخ';

  @override
  String get repeat => 'تکرار';

  @override
  String get editRepeatScope => 'ویرایش مورد تکرارشونده';

  @override
  String get deleteRepeatScope => 'حذف مورد تکرارشونده';

  @override
  String get thisOccurrence => 'همین نوبت';

  @override
  String get thisOccurrenceDescription =>
      'فقط نوبتی که باز کرده‌اید تحت تأثیر قرار می‌گیرد.';

  @override
  String get entireSeries => 'کل مجموعه';

  @override
  String get entireSeriesDescription =>
      'این کار روی مجموعهٔ تکرارشونده اعمال می‌شود.';

  @override
  String get occurrenceDateTitleOnly =>
      'در این نوبت فقط عنوان و تاریخ قابل تغییر است. زمان و جزئیات دیگر از مجموعه می‌آیند.';

  @override
  String deleteItemConfirmation(String title) {
    return '«$title» حذف شود؟';
  }

  @override
  String deleteOccurrenceConfirmation(String title) {
    return 'همین نوبت از «$title» حذف شود؟';
  }

  @override
  String deleteSeriesConfirmation(String title) {
    return 'کل مجموعهٔ تکرارشوندهٔ «$title» حذف شود؟';
  }

  @override
  String get itemDeleted => 'حذف شد';

  @override
  String get never => 'هرگز';

  @override
  String get everyDay => 'هر روز';

  @override
  String get everyWeekday => 'هر روز کاری';

  @override
  String get everyWeek => 'هر هفته';

  @override
  String get everyMonth => 'هر ماه';

  @override
  String get everyYear => 'هر سال';

  @override
  String get customRepeat => 'سفارشی';

  @override
  String get repeatType => 'نوع تکرار';

  @override
  String get frequency => 'بازه تکرار';

  @override
  String get every => 'هر';

  @override
  String get unit => 'واحد';

  @override
  String get day => 'روز';

  @override
  String get week => 'هفته';

  @override
  String get month => 'ماه';

  @override
  String get year => 'سال';

  @override
  String get byDueDates => 'بر اساس تاریخ سررسید';

  @override
  String get byCompletionDate => 'بر اساس تاریخ انجام';

  @override
  String get invalidRepeat => 'بازه‌ای بین ۱ تا ۹۹۹۹ وارد کنید.';

  @override
  String repeatEveryDays(int count) {
    return 'هر $count روز';
  }

  @override
  String repeatEveryWeeks(int count) {
    return 'هر $count هفته';
  }

  @override
  String repeatEveryMonths(int count) {
    return 'هر $count ماه';
  }

  @override
  String repeatEveryYears(int count) {
    return 'هر $count سال';
  }

  @override
  String get undo => 'بازگردانی';

  @override
  String get subtasks => 'زیرکارها';

  @override
  String get noSubtasks => 'هنوز زیرکاری وجود ندارد';

  @override
  String get addSubtask => 'افزودن زیرکار';

  @override
  String get captureFirst => 'اول ثبت کنید، بعداً مرتب کنید.';

  @override
  String get inboxTaskDescription => 'کارها و یادآورها';

  @override
  String get inboxNoteDescription => 'ایده‌ها و افکار';

  @override
  String get inboxFileDescription => 'پی‌دی‌اف، عکس و سند';

  @override
  String get inboxLinkDescription => 'مقاله‌ها و وب‌سایت‌ها';

  @override
  String get inboxEventDescription => 'برنامه‌ها و قرارها';

  @override
  String get noInboxEvents => 'هنوز رویدادی در صندوق ورودی نیست.';

  @override
  String get inboxEmptyMessage =>
      'هنوز چیزی اینجا نیست. مواردی که ثبت می‌کنید تا زمان انتقال به پروژه در صندوق ورودی می‌مانند.';

  @override
  String get moveToProject => 'انتقال به پروژه';

  @override
  String moveItemConfirm(int count, String project) {
    return 'انتقال $count مورد به $project؟';
  }

  @override
  String get inboxTasks => 'کارها';

  @override
  String get today => 'امروز';

  @override
  String get tomorrow => 'فردا';

  @override
  String get overdue => 'سررسید گذشته';

  @override
  String get noDate => 'بدون تاریخ';

  @override
  String get allProjects => 'همه پروژه‌ها';

  @override
  String get allAreas => 'همه حوزه‌ها';

  @override
  String get allTypes => 'همه انواع';

  @override
  String get allStatuses => 'همه وضعیت‌ها';

  @override
  String get activeTasks => 'کارهای فعال';

  @override
  String get calendarFilters => 'فیلترهای تقویم';

  @override
  String get apply => 'اعمال';

  @override
  String get anyPriority => 'هر اولویتی';

  @override
  String get search => 'جستجو';

  @override
  String get searchTasks => 'جستجوی کارها';

  @override
  String get noMatchingTasks => 'کاری با این فیلترها پیدا نشد.';

  @override
  String get noMatchingUpcoming => 'موردی با این فیلترها پیدا نشد.';

  @override
  String get clearFilters => 'پاک کردن فیلترها';

  @override
  String get noNotes => 'هنوز یادداشتی نیست';

  @override
  String get noFiles => 'هنوز فایلی نیست';

  @override
  String get noLinks => 'هنوز پیوندی نیست';

  @override
  String get noUpcoming => 'فعلاً چیزی در پیش نیست';

  @override
  String get noInboxItems => 'صندوق ورودی خالی است';

  @override
  String get noCalendarItems => 'هنوز مورد زمان‌بندی‌شده‌ای نیست';

  @override
  String get settings => 'تنظیمات';

  @override
  String get language => 'زبان';

  @override
  String get reminders => 'یادآورها';

  @override
  String reminderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count یادآور',
      one: '۱ یادآور',
    );
    return '$_temp0';
  }

  @override
  String get onTime => 'سرِ وقت';

  @override
  String get fiveMinutesBefore => '۵ دقیقه قبل';

  @override
  String get fifteenMinutesBefore => '۱۵ دقیقه قبل';

  @override
  String get thirtyMinutesBefore => '۳۰ دقیقه قبل';

  @override
  String get oneHourBefore => '۱ ساعت قبل';

  @override
  String get oneDayBefore => '۱ روز قبل';

  @override
  String get customReminder => 'سفارشی...';

  @override
  String customReminderDuration(int days, int hours, int minutes) {
    return '$days روز و $hours ساعت و $minutes دقیقه قبل';
  }

  @override
  String reminderDaysUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# روز',
      one: '# روز',
    );
    return '$_temp0';
  }

  @override
  String reminderHoursUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# ساعت',
      one: '# ساعت',
    );
    return '$_temp0';
  }

  @override
  String reminderMinutesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# دقیقه',
      one: '# دقیقه',
    );
    return '$_temp0';
  }

  @override
  String reminderBefore(String duration) {
    return '$duration قبل';
  }

  @override
  String get days => 'روز';

  @override
  String get hours => 'ساعت';

  @override
  String get minutes => 'دقیقه';

  @override
  String get none => 'هیچ‌کدام';

  @override
  String get reminderPermissionTitle => 'اجازهٔ اعلان یادآورها';

  @override
  String get reminderPermissionExplanation =>
      'Second Brain برای اعلام به‌موقع یادآور کارها و رویدادها، حتی هنگام بسته بودن برنامه، به اعلان‌ها و دسترسی زنگ هشدار اندروید نیاز دارد. اگر این اجازه‌ها را ندهید نیز می‌توانید یادآورها را ذخیره کنید.';

  @override
  String get allowNotifications => 'اجازهٔ اعلان‌ها';

  @override
  String get notNow => 'فعلاً نه';

  @override
  String get reminderPermissionDenied =>
      'یادآور ذخیره شد، اما اعلان‌ها غیرفعال هستند. اجازهٔ اعلان را در تنظیمات سیستم فعال کنید.';

  @override
  String get exactAlarmPermissionDenied =>
      'اعلان‌ها مجاز هستند، اما دسترسی «زنگ هشدار و یادآورها» در اندروید خاموش است. برای دریافت به‌موقع اعلان‌ها آن را فعال کنید.';

  @override
  String get reminderNotificationsUnavailable =>
      'این پلتفرم نمی‌تواند اعلان پس‌زمینه بفرستد. یادآورها هنگام باز بودن برنامه نمایش داده می‌شوند.';

  @override
  String get webBackgroundAlertsUnavailable =>
      'مرورگرها اعلان پس‌زمینهٔ زمان‌بندی‌شده را پشتیبانی نمی‌کنند. این یادآور فقط وقتی Second Brain باز است اعلان می‌دهد.';

  @override
  String get notificationSettings => 'تنظیمات اعلان';

  @override
  String get browserNotificationSettingsHint =>
      'مجوزهای این وب‌سایت را از نوار نشانی یا تنظیمات سایت مرورگر باز کنید، اعلان‌ها را مجاز کنید و Second Brain را دوباره بارگیری کنید.';

  @override
  String reminderDue(String title) {
    return 'یادآور: $title';
  }

  @override
  String get open => 'باز کردن';

  @override
  String get ok => 'باشه';

  @override
  String get add => 'افزودن';

  @override
  String get addMenuTask => 'کار';

  @override
  String get addMenuNote => 'یادداشت';

  @override
  String get addMenuFile => 'فایل';

  @override
  String get addMenuLink => 'پیوند';

  @override
  String get addMenuEvent => 'رویداد';

  @override
  String get systemLanguage => 'زبان دستگاه';

  @override
  String get english => 'انگلیسی';

  @override
  String get persian => 'فارسی';

  @override
  String get saveFailed => 'ذخیره نشد. دوباره تلاش کنید.';

  @override
  String get loadFailed => 'داده‌های محلی بارگذاری نشدند.';

  @override
  String get nameRequired => 'نام را وارد کنید.';

  @override
  String get confirm => 'تأیید';

  @override
  String projectCount(int count) {
    return '$count پروژه';
  }

  @override
  String get library => 'کتابخانه';

  @override
  String get searchLibrary =>
      'جستجوی یادداشت‌ها، فایل‌ها، پیوندها، برچسب‌ها یا پروژه‌ها';

  @override
  String get libraryFilters => 'فیلترهای کتابخانه';

  @override
  String get includeArchived => 'نمایش پروژه‌های بایگانی‌شده';

  @override
  String get noLibraryResults => 'موردی با این فیلترها پیدا نشد.';

  @override
  String get back => 'بازگشت';

  @override
  String get sortBy => 'مرتب‌سازی بر اساس';

  @override
  String get recentlyUpdated => 'آخرین تغییر';

  @override
  String get nameAscending => 'نام، الف تا ی';

  @override
  String get largestFirst => 'بزرگ‌ترین ابتدا';

  @override
  String get localData => 'داده‌ها';

  @override
  String get calendarDisplay => 'تقویم نمایشی';

  @override
  String get gregorianCalendar => 'میلادی';

  @override
  String get showGregorianDates => 'نمایش تاریخ‌های میلادی';

  @override
  String get hideGregorianDates => 'پنهان کردن تاریخ‌های میلادی';

  @override
  String get jalaliCalendar => 'جلالی';

  @override
  String get appearanceAccessibility => 'نمایش و دسترس‌پذیری';

  @override
  String get theme => 'پوسته';

  @override
  String get systemTheme => 'مطابق تنظیم دستگاه';

  @override
  String get lightTheme => 'روشن';

  @override
  String get darkTheme => 'تیره';

  @override
  String get textSize => 'اندازهٔ متن';

  @override
  String get standardTextSize => 'معمولی';

  @override
  String get largeTextSize => 'بزرگ';

  @override
  String get largestTextSize => 'بزرگ‌ترین';

  @override
  String get backupAndRestore => 'پشتیبان‌گیری و بازیابی';

  @override
  String get backupRestoreDescription =>
      'از فضای کاری محلی خروجی بگیرید یا نسخهٔ پشتیبان را بازیابی کنید.';

  @override
  String get exportBackup => 'خروجی پشتیبان';

  @override
  String get exportBackupDescription =>
      'نسخه‌ای زمان‌دار از داده‌ها و فایل‌های اصلی ذخیره کنید.';

  @override
  String get restoreBackup => 'بازیابی از پشتیبان';

  @override
  String get restoreBackupDescription =>
      'پشتیبان را پیش از جایگزینی این فضای کاری بررسی کنید.';

  @override
  String get backupEncryptionNotice =>
      'نسخه‌های پشتیبان رمزگذاری نمی‌شوند. هر کسی که به فایل دسترسی داشته باشد می‌تواند محتوای آن را بخواند. فایل را در مکانی خصوصی نگه دارید.';

  @override
  String get latestBackup => 'آخرین پشتیبان موفق';

  @override
  String get backupDate => 'تاریخ پشتیبان';

  @override
  String get backupFormatVersion => 'نسخهٔ قالب';

  @override
  String get backupFileSize => 'حجم فایل پشتیبان';

  @override
  String get backupOriginalFileBytes => 'حجم فایل‌های اصلی';

  @override
  String get backupAreas => 'حوزه‌ها';

  @override
  String get backupProjects => 'پروژه‌ها';

  @override
  String get backupFolders => 'پوشه‌ها';

  @override
  String get backupTags => 'برچسب‌ها';

  @override
  String get backupTasks => 'وظایف';

  @override
  String get backupNotes => 'یادداشت‌ها';

  @override
  String get backupDrafts => 'پیش‌نویس یادداشت‌ها';

  @override
  String get backupFiles => 'فایل‌ها';

  @override
  String get backupLinks => 'پیوندها';

  @override
  String get backupEvents => 'رویدادها';

  @override
  String get backupOccurrences => 'سوابق تکرار';

  @override
  String get backupRelationships => 'پیوندهای میان موارد';

  @override
  String get saveBackup => 'ذخیرهٔ پشتیبان';

  @override
  String get chooseBackupFile => 'انتخاب فایل پشتیبان';

  @override
  String get replaceLocalData => 'جایگزینی داده‌های محلی';

  @override
  String get replaceDataWarning =>
      'همهٔ داده‌های این دستگاه جایگزین می‌شوند. ابتدا یک نسخهٔ ایمنی جداگانه ذخیره خواهد شد.';

  @override
  String get saveSafetyCopy => 'ذخیرهٔ نسخهٔ ایمنی';

  @override
  String get safetyCopyCanceled => 'بازیابی لغو شد، چون نسخهٔ ایمنی ذخیره نشد.';

  @override
  String get invalidBackupFile =>
      'اعتبار این نسخهٔ پشتیبان تأیید نشد. هیچ دادهٔ محلی تغییر نکرد.';

  @override
  String get backupExported => 'نسخهٔ پشتیبان با موفقیت ذخیره شد.';

  @override
  String get backupRestored => 'فضای کاری با موفقیت بازیابی شد.';

  @override
  String get backupFailed =>
      'عملیات پشتیبان‌گیری کامل نشد. اگر بازیابی متوقف شده باشد، فضای کاری قبلی در اجرای بعدی برنامه بازیابی می‌شود.';
}
