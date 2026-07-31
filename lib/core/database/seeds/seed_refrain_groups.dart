import 'package:drift/drift.dart';

import '../app_database.dart';

/// The 8 thematic groups from quran-refrains-segment-v2-50.md, in the
/// source's own order (A–H). `notesBn` carries each group's "শেখার নোট"
/// (teaching note) verbatim — the source ties this note to the GROUP, not
/// to any individual refrain, hence it lives here rather than on
/// Refrains.teachingNoteBn (left null for all 50 refrains).
///
/// Row IDs are relied on in seed_refrains.dart to equal 1-based list
/// position (A=1 … H=8), on the assumption these 8 rows are inserted
/// first, in order, into an empty table.
final List<RefrainGroupsCompanion> seedRefrainGroups = [
  _g('আল্লাহর গুণবাচক জোড়া নাম', 'sparkles', 1,
      'এই ৮টি জোড়া লক্ষ্য করুন — কুরআন কখনো এলোমেলোভাবে গুণ জোড়া লাগায় না। '
      'ক্ষমা+দয়া একসাথে, শক্তি+প্রজ্ঞা একসাথে। প্রতিটি জোড়া প্রসঙ্গ অনুযায়ী '
      'নির্বাচিত।'),
  _g('তাওহীদ, সৃষ্টি ও ক্ষমতা', 'globe', 2,
      '"কুন ফায়াকূন" — মাত্র দুটি শব্দ, অথচ সৃষ্টির পুরো প্রক্রিয়া বর্ণনা করে। '
      'এটাই কুরআনের ভাষার শক্তি।'),
  _g('নিদর্শন ও চিন্তার আহ্বান', 'eye', 3,
      '"কুল্লু নাফসিন" আয়াতটির পুরো রূপ "প্রত্যেক প্রাণীই মৃত্যুর স্বাদ গ্রহণ '
      'করবে" — আপনার শেখা "নাফস" (#১১৬) ও "মাওত" (#১৯৫) শব্দ দুটো একসাথে '
      'এখানে।'),
  _g('জান্নাত ও জাহান্নামের বর্ণনা', 'flame', 4,
      '"মিসকালা যাররাতিন" সূরা আয-যিলযালের বিখ্যাত ন্যায়বিচারের আয়াত — অণু '
      'পরিমাণ ভালো বা মন্দ কাজও হিসাবের বাইরে যাবে না।'),
  _g('প্রশংসা ও সম্বোধন', 'megaphone', 5,
      'এই ৬টি সম্বোধন লক্ষ্য করুন — কুরআন ভিন্ন ভিন্ন শ্রোতাকে ভিন্নভাবে '
      'সম্বোধন করে (মুমিন, সাধারণ মানুষ, কিতাবীগণ, নবীদের নিজ সম্প্রদায়)। '
      '"ইয়া কওমি" আসে যখন কোনো নবী নিজের সম্প্রদায়কে সম্বোধন করেন — নূহ, হুদ, '
      'সালেহ, শুয়াইব সবাই এই একই কাঠামো ব্যবহার করেছেন।'),
  _g('মুমিন ও কাফিরের বৈশিষ্ট্য', 'users', 6,
      '#৩৩ ও #৩৬ ইচ্ছাকৃতভাবে পাশাপাশি রাখা হয়েছে — "আল্লাযীনা আমানূ" বনাম '
      '"আল্লাযীনা কাফারূ" একই বাক্যগঠন, বিপরীত অর্থ। এই কনট্রাস্ট শেখানো '
      'একসাথে মনে রাখতে সাহায্য করে।'),
  _g('নবীদের আহ্বান', 'scroll', 7,
      '"ফাত্তাকুল্লাহা ওয়া আতী\'ঊনি" সূরা আশ-শুআরায় নূহ, হুদ, সালেহ, লূত, '
      'শুয়াইব — প্রত্যেক নবীর মুখে হুবহু একই বাক্যে আসে। এটি আপনার প্রস্তাবিত '
      '"নবীদের কাহিনী" শব্দভান্ডার সেগমেন্টের সাথে নিখুঁতভাবে যুক্ত হবে।'),
  _g('তাসবীহ, অভিবাদন ও উদ্দেশ্য-বাক্য', 'moon-star', 8,
      '#৭ ও #৮ ("আলা/ইলা সিরাতিম মুস্তাকীম") সরাসরি আপনার Day ৬-৭-এ শেখা '
      'ফাতিহার "ইহদিনাস সিরাতাল মুস্তাকীম"-এর সাথে যুক্ত — এটি একটি চমৎকার '
      'কলব্যাক মুহূর্ত তৈরি করবে।'),
];

RefrainGroupsCompanion _g(String titleBn, String icon, int sort, String notes) {
  return RefrainGroupsCompanion.insert(
    titleBn: titleBn,
    icon: icon,
    sort: sort,
    notesBn: Value(notes),
  );
}
