HEAVENCO LIFESTYLE — Supabase সংযোগ (মোবাইল + পাসওয়ার্ড, OTP ছাড়া)

এই ZIP-টি আপনার Supabase প্রজেক্টে কনফিগার করা হয়েছে:
Project URL: https://fxgudzkthqtfvslisdjb.supabase.co
Publishable key অ্যাপের supabase-cloud.js-এ রাখা আছে। এটি public client key; service_role/secret key নয়।

গুরুত্বপূর্ণ: নতুন/খালি Database হলে SQL দুই ধাপে চালান।

ধাপ ১ — মূল Database তৈরি
১) Supabase Dashboard → SQL Editor → New query খুলুন।
২) এই ZIP-এর supabase_setup.sql ফাইলের সম্পূর্ণ কোড পেস্ট করুন।
৩) Run চাপুন। Success হলে পরের ধাপে যান।

ধাপ ২ — OTP ছাড়া মোবাইল + পাসওয়ার্ড লগইন Migration
১) SQL Editor-এ আরেকটি New query খুলুন।
২) SUPABASE_NO_OTP_MIGRATION.sql-এর সম্পূর্ণ কোড পেস্ট করুন।
৩) Run চাপুন।

ধাপ ৩ — Email Auth সেটিং
১) Supabase Dashboard → Authentication → Providers → Email খুলুন।
২) Email provider Enable রাখুন।
৩) Confirm email OFF করে Save করুন।
৪) Phone provider OFF রাখুন। Twilio/SMS লাগবে না।

ধাপ ৪ — এই ZIP-টি ওয়েবসাইটে প্রকাশ
এই ZIP-এর সব ফাইল একসঙ্গে Extract করে Netlify বা আপনার HTTPS hosting-এ deploy করুন। পুরোনো ফাইলের বদলে এই সংস্করণ ব্যবহার করুন। supabase-cloud.js ও index.html একই ফোল্ডারে থাকতে হবে।

ধাপ ৫ — প্রথম Admin অ্যাকাউন্ট
১) প্রকাশিত অ্যাপ খুলুন → Admin Login → নতুন অ্যাডমিন অ্যাকাউন্ট তৈরি।
২) নির্ধারিত Admin মোবাইল: 01349459394। অ্যাডমিনের নাম ও অন্তত ৬ অক্ষরের পাসওয়ার্ড দিন।
৩) অ্যাকাউন্ট তৈরি হলে SQL Editor-এ এই SQL চালান:
update public.hl_profiles
set role='admin', status='active', paid_until='infinity'
where phone='+8801349459394';
৪) এবার Admin Login-এ 01349459394 ও সেই পাসওয়ার্ড দিয়ে প্রবেশ করুন।

সাধারণ ব্যবহারকারী
ব্যবহারকারী মোবাইল নম্বর ও পাসওয়ার্ড দিয়ে সাইন আপ করবেন। অ্যাপ ভেতরে মোবাইল নম্বর থেকে private email alias তৈরি করে Supabase Email/Password Auth ব্যবহার করে; ব্যবহারকারীকে ইমেইল দিতে হয় না। বাংলাদেশের 01... এবং +8801... একই login alias-এ normalize হয়।

নিরাপত্তা
- RLS চালু আছে; ব্যবহারকারী নিজের profile, app data ও payment request-ই দেখতে পারবেন।
- Profile-এর role, trial ও paid status কেবল Admin update করতে পারবেন।
- Publishable key browser app-এ রাখা যায়। service_role/secret key কখনো HTML/JS-এ দেবেন না।
- Alias পদ্ধতিতে আসল ইমেইল সংগ্রহ হয় না, তাই ইমেইল-ভিত্তিক password reset সম্ভব নয়। নিরাপদ Admin-assisted password reset আলাদাভাবে তৈরি করতে হবে।
- প্রথম SQL setup-টি আগে না চালালে migration একা কাজ করবে না।


৭ দিনের Trial ও Subscription নিয়ম
- নতুন অ্যাকাউন্ট তৈরি হলেই সার্ভার-সময় অনুযায়ী ৭ দিনের ফ্রি ট্রায়াল শুরু হবে।
- মেয়াদ শেষ হলে ব্যবহারকারী একই মোবাইল নম্বর/পাসওয়ার্ড দিয়ে লগইন করতে পারবেন, কিন্তু অ্যাপের ব্যক্তিগত ডেটা ও ফিচার লক থাকবে।
- লগইন অবস্থায় প্যাকেজের পেমেন্ট তথ্য ও TrxID জমা দিতে পারবেন।
- অ্যাডমিন পেমেন্ট যাচাই করে অনুমোদন দিলে profile status=active এবং প্যাকেজ অনুযায়ী paid_until সেট হবে।
- এরপর আগের একই অ্যাকাউন্টে লগইন করলেই আগের Supabase-এ রাখা ডেটা আবার লোড হবে; নতুন অ্যাকাউন্ট লাগবে না।
- মেয়াদোত্তীর্ণ অবস্থায় অ্যাপ ডেটা pull/push বন্ধ থাকে এবং Database RLS-ও ডেটা access আটকায়।
