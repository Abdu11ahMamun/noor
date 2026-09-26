/// All user-facing Bengali strings. No hardcoded Bengali in widgets.
/// Usage: import 'package:noor/core/l10n/strings_bn.dart';
///        Text(S.appName)
class S {
  S._();

  // ─── App ──────────────────────────────────────────
  static const appName = 'নূর';
  static const loading = 'লোড হচ্ছে...';
  static const comingSoon = 'শীঘ্রই আসছে';

  // ─── Onboarding ───────────────────────────────────
  static const onboardingHeadline = '৫০ দিনে কুরআনের ৭৫% শব্দ চিনুন';
  static const onboardingSubtext =
      'প্রতিদিন মাত্র ৫টি শব্দ শিখুন — যে শব্দগুলো আপনি প্রতিদিন নামাযে পড়েন।';
  static const afterFajr = 'ফজরের পরে';
  static const afterIsha = 'এশার পরে';
  static const ownChoice = 'নিজে ঠিক করব';
  static const onboardingCta = 'শুরু করি →';

  // ─── Home ─────────────────────────────────────────
  static const greeting = 'আসসালামু আলাইকুম ☾';
  static const streakLabel = 'ধারাবাহিকতা';
  static const daysUnit = 'দিন';
  static const coveragePrefix = 'কুরআনের';
  static const coverageSuffix = 'বার-আসা শব্দ এখন আপনার চেনা';
  static const todayLesson = 'আজকের পাঠ';
  static const dayOrdinalSuffix = 'তম দিন';
  static const newWords = 'টি নতুন শব্দ';
  static const reviews = 'টি রিভিউ';
  static const approxMinutes = 'আনুমানিক';
  static const minutes = 'মিনিট';
  static const startCta = 'শুরু করি →';
  static const gardenTitle = '🌱 আপনার শব্দ বাগান';
  static const gardenNeedsCare = 'টি গাছের যত্ন প্রয়োজন →';
  static const gardenAllHealthy = 'সব গাছ সতেজ ✓';
  static const gardenHealthy = 'সতেজ';
  static const gardenFading = 'যত্ন প্রয়োজন শীঘ্রই';
  static const gardenWilting = 'যত্নের প্রয়োজন';
  static const gardenNotYetLearned = 'এখনো শেখা হয়নি';
  static const dailySpark = '✦ আজকের চেনা মুহূর্ত';
  static const didYouKnow = 'জানেন কি?';
  static const todayLessonDone = 'আজকের পাঠ সম্পন্ন ✓';
  static const practiceMore = 'আরও অনুশীলন করি';

  // ─── Flashcard ────────────────────────────────────
  static const wordAppearedInQuran = 'কুরআনে এই শব্দটি এসেছে —';
  static const timesExclaim = 'বার! কী হতে পারে শব্দটি?';
  static const seeWord = 'শব্দটি দেখি';
  static const seeInAyah = 'আয়াতে দেখি';
  static const sayInOwnWords = 'নিজের ভাষায় বলি';
  static const usedInAyah = 'আয়াতে ব্যবহার';
  static const selfExplainPrompt = 'নিজের ভাষায় বলুন — এই শব্দের অর্থ কী?';
  static const selfExplainHint = '(জোরে বলুন বা মনে মনে ভাবুন)';
  static const understood = 'বুঝেছি →';
  static const confidencePrompt = 'এই শব্দটি মনে রাখা আপনার জন্য —';
  static const hard = 'কঠিন';
  static const okay = 'মোটামুটি';
  static const easy = 'সহজ';
  static const continueToQuiz = 'কুইজ দিই →';

  // ─── Quiz ─────────────────────────────────────────
  static const questionOf = 'প্রশ্ন';
  static const meaningQuestion = 'এই শব্দের অর্থ কী?';
  static const wordQuestion = 'কোন শব্দটি সঠিক?';
  static const confident = 'নিশ্চিত';
  static const notConfident = 'নিশ্চিত না';
  static const correct = '✓ সঠিক!';
  static const wrongCorrectWas = 'সঠিক উত্তর:';
  static const submit = 'জমা দিন';
  static const nextQuestion = 'পরের প্রশ্ন →';
  static const tryAgain = 'আরেকবার দেখি →';
  static const memoryHint = 'মনে রাখার সূত্র';
  static const quizDone = 'আজকের অনুশীলন শেষ! ✦';
  static const wordsStrengthened = 'টি শব্দ মজবুত হয়েছে';

  // ─── Session complete ─────────────────────────────
  static const todayAchievement = 'আজকের অর্জন';
  static const newSprouts = 'টি নতুন চারা রোপণ হলো 🌱';
  static const tomorrowTeaser = 'আগামীকাল: এমন একটি শব্দ যা এসেছে';
  static const times = 'বার…';
  static const shareCta = 'শেয়ার করি';
  static const goHome = 'হোমে ফিরি';
  // Shown instead of the tomorrow-teaser card when getCurrentDayNumber's
  // day is already fully complete — i.e. every seeded day is done, so
  // there is no "tomorrow's word" left to tease.
  static const allWordsLearnedTeaser = 'আপনি সবগুলো শব্দ শেষ করেছেন! ✦';

  // ─── Learn Hub ────────────────────────────────────
  static const learn = 'শেখা';
  static const vocab = '২৫০ শব্দ';
  static const refrains = 'বারবার আসা বাক্য';
  static const salahSurahs = 'নামাযের সূরা';
  static const namesOfAllah = 'আল্লাহর ৯৯ নাম';
  static const unlocksAfterDay = 'তম দিনের পর খুলবে';

  // ─── Day Path ─────────────────────────────────────
  static const fatihaMilestoneCaption = 'সূরা ফাতিহার সব শব্দ';

  // ─── Refrains ─────────────────────────────────────
  static const learnedSuffix = ' শেখা';
  static const wordBridgeCaption = 'আপনি ইতিমধ্যে এই শব্দগুলো জানেন';

  // ─── Word Detail ──────────────────────────────────
  static const whereLearned = 'কোথায় শিখেছি';

  // ─── Games ────────────────────────────────────────
  static const games = 'খেলা';
  static const scramble = 'শব্দ সাজাই';
  static const memoryMatch = 'জোড়া মেলাই';
  static const dailyChallenge = 'আজকের ধাঁধা';
  static const learnFirstHint = 'আগে কয়েকটি শব্দ শিখে নিন 🌱';
  static const scrambleNotReady =
      'আরও কিছু শব্দ শিখুন, তারপর এই খেলাটি খেলতে পারবেন 🌱';
  static const scrambleClear = 'পরিষ্কার করি';
  static const scrambleCheck = 'মিলিয়ে দেখি';
  static const scrambleNewGame = 'নতুন খেলা';
  // Generic "not enough learned words yet" empty-state message — shared
  // across every game screen that needs one (Memory Match first, Daily
  // Challenge is the 2nd use), rather than a near-duplicate string per
  // game with slightly different wording.
  static const notEnoughWordsHint =
      'আরও শব্দ শিখুন, তারপর এই খেলাটি খেলতে পারবেন 🌱';
  static const memoryMatchComplete = 'সব জোড়া মিলে গেছে! ✦';
  static const memoryMatchNewGame = 'নতুন খেলা';
  static const pairsMatchedSuffix = ' জোড়া মিলেছে';
  static const attemptsSuffix = 'টি চেষ্টা';
  static const dailyChallengeCompletedToday = 'আজকের ধাঁধা সম্পন্ন! ধাঁধা ধারা: ';
  static const dailyChallengeStreakSuffix = ' দিন';
  static const dailyChallengeNewStreakPrefix = 'ধাঁধা ধারা: ';
  static const dailyChallengeNewStreakSuffix = ' দিন 🔥';
  static const dailyChallengeFinish = 'ধাঁধা শেষ করি';

  // ─── Journey ──────────────────────────────────────
  static const myJourney = 'আমার যাত্রা';
  static const badges = 'ব্যাজসমূহ';
  static const shareCard = 'শেয়ার কার্ড তৈরি করি';
  static const careForAll = 'সব যত্ন নিই →';
  static const learnedWordsLabel = 'শেখা শব্দ';
  static const gardenPlantsLabel = 'বাগানের গাছ';
  static const badgeSystemComingSoon = 'ব্যাজ সিস্টেম শীঘ্রই আসছে';
  static const seeAll = 'সব দেখি →';

  // ─── Tasbih ───────────────────────────────────────
  static const tasbihJourney = '৯৯ নামের তসবীহ যাত্রা';
  static const previous = '← আগের';
  static const nextBead = 'পরের বেড →';
  static const verificationPending = 'সংখ্যা যাচাই চলছে';

  // ─── Pocket Tasbih ────────────────────────────────
  static const pocketTasbih = 'পকেট তসবীহ';
  static const timesUnit = 'বার';
  static const tasbihTodayLabel = 'আজ';
  static const tasbihAllTimeLabel = 'সর্বমোট';
  static const tasbihReset = 'রিসেট করি';
  static const confirmAreYouSure = 'আপনি কি নিশ্চিত?';
  static const cancel = 'বাতিল';
  static const tasbihTapHint = 'গুনতে ট্যাপ করুন';
  static const tasbihCompletedCycles = 'সম্পন্ন চক্র';

  // ─── Nav tabs ─────────────────────────────────────
  static const navHome = 'হোম';
  static const navLearn = 'শেখা';
  static const navGames = 'খেলা';
  static const navJourney = 'আমার যাত্রা';

  // ─── Settings / About ─────────────────────────────
  static const settings = 'সেটিংস';
  static const about = 'সম্পর্কে ও উৎস';
  static const reportError = 'ভুল রিপোর্ট করুন';
  static const alhamdulillah = 'আলহামদুলিল্লাহ ✦';

  // Settings screen sections
  static const sectionLearningTime = 'শেখার সময়';
  static const sectionDisplay = 'দেখার ধরন';
  static const sectionAudio = 'অডিও';
  static const sectionLanguage = 'ভাষা';

  static const themeLabel = 'থিম';
  static const themeLight = 'আলো';
  static const themeDark = 'অন্ধকার';
  static const themeSystem = 'সিস্টেম অনুযায়ী';

  static const fontSizeLabel = 'ফন্টের আকার';
  static const fontSizePreviewSample = 'এটি একটি নমুনা লেখা';

  static const audioAutoplayLabel = 'অটোপ্লে';
  static const audioComingSoonCaption =
      'অডিও ফাইল এখনো যুক্ত হয়নি — শীঘ্রই আসছে';

  static const languageBangla = 'বাংলা';
  static const languageEnglish = 'English';
  static const languageEnglishComingSoon =
      'শীঘ্রই সম্পূর্ণ ইংরেজি সাপোর্ট আসছে';

  // About & Credits screen
  static const missionStatement =
      'একটি সাদাকা প্রকল্প — বিনামূল্যে, চিরকালের জন্য';
  static const sourcesHeading = 'উৎস ও কৃতজ্ঞতা';
  static const sourceQuranicCorpus = 'শব্দ বিশ্লেষণ: Quranic Arabic Corpus';
  // Deliberately worded to NOT claim formal permission has been granted —
  // that process is still pending as of this chunk.
  static const sourceWordlistBasis =
      "শব্দ তালিকার ভিত্তি: Understand Al-Qur'an Academy (অনুমতির প্রক্রিয়া চলমান)";
  static const contentReviewNote =
      'সব কনটেন্ট "যাচাইকৃত" চিহ্নিত হওয়ার আগে পর্যালোচনা করা হয়।';
  static const versionLabel = 'সংস্করণ';
  static const versionNumber = '১.০.০';
  static const reportErrorSubject = 'নূর অ্যাপ — ভুল রিপোর্ট';

  // ─── SRS ──────────────────────────────────────────
  static const again = 'আবার';
  static const hardReview = 'কঠিন';
  static const good = 'ঠিক আছে';
  static const easyReview = 'সহজ';
}