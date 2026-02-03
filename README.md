# Flutter Jarvis Hands-free Guide

এই ডিরেক্টরিতে আপনার Flutter Jarvis অ্যাপটিকে পুরোপুরি Hands-free করার জন্য প্রয়োজনীয় কোড এবং কনফিগারেশন দেওয়া হলো।

## মূল ফিচারসমূহ:
1. **Wake Word Detection:** 'Jarvis' বললে অ্যাপ অ্যাক্টিভেট হবে। (Porcupine ব্যবহার করে)
2. **Foreground Service:** ব্যাকগ্রাউন্ড বা লক স্ক্রিনেও কাজ করবে।
3. **Beep Feedback:** Wake word শোনার পর একটি কমান্ড পাওয়ার সংকেত দেবে।
4. **Auto STT to Gemini:** নিজে থেকেই কমান্ড শুনে Gemini API থেকে উত্তর নিয়ে আসবে।
5. **Battery Optimization Handling:** অ্যাপ যেন বন্ধ না হয়ে যায় তার ব্যবস্থা।

## ফাইলসমূহ:
- `pubspec.yaml`: প্রয়োজনীয় ডিপেন্ডেন্সি।
- `android/app/src/main/AndroidManifest.xml`: পারমিশন এবং সার্ভিস কনফিগারেশন।
- `lib/services/foreground_service.dart`: ফরগ্রাউন্ড সার্ভিস লজিক।
- `lib/services/wake_word_service.dart`: 'Jarvis' শোনার লজিক।
- `lib/main.dart`: মূল অ্যাপ ইন্টিগ্রেশন।
