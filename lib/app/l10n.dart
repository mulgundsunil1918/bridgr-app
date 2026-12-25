/// Navigation, headings and buttons in Kannada and Hindi. Medical wording stays
/// in English until a clinician who speaks the language has reviewed it.
String currentLang = 'en';

const languages = {'en': 'English', 'kn': 'ಕನ್ನಡ', 'hi': 'हिन्दी'};

String tr(String s) => switch (currentLang) {
  'kn' => _words[s]?.$1 ?? s,
  'hi' => _words[s]?.$2 ?? s,
  _ => s,
};

const _words = <String, (String, String)>{
  'Overview': ('ಮುಖ್ಯ ನೋಟ', 'सारांश'),
  'Today': ('ಇಂದು', 'आज'),
  'Journey': ('ಪಯಣ', 'सफ़र'),
  'Care': ('ಆರೈಕೆ', 'देखभाल'),
  'Track': ('ಟ್ರ್ಯಾಕ್', 'ट्रैक'),
  'Services': ('ಸೇವೆಗಳು', 'सेवाएं'),
  'Doctors': ('ವೈದ್ಯರು', 'डॉक्टर'),
  'Shop': ('ಅಂಗಡಿ', 'दुकान'),
  'Family': ('ಕುಟುಂಬ', 'परिवार'),
  'Get help now': ('ಈಗಲೇ ಸಹಾಯ', 'अभी मदद लें'),
  'Next': ('ಮುಂದೆ', 'आगे'),
  'Overdue': ('ತಡವಾಗಿದೆ', 'देर हो गई'),
  'Book': ('ಬುಕ್ ಮಾಡಿ', 'बुक करें'),
  'Mark as done': ('ಆಗಿದೆ', 'हो गया'),
  'Done': ('ಆಯಿತು', 'हो गया'),
  'Coming up': ('ಮುಂಬರುವುದು', 'आने वाला'),
  'This week': ('ಈ ವಾರ', 'इस हफ़्ते'),
  'Reminders': ('ಜ್ಞಾಪನೆಗಳು', 'याद दिलाएँ'),
  'Messages': ('ಸಂದೇಶಗಳು', 'संदेश'),
  'Records': ('ದಾಖಲೆಗಳು', 'रिकॉर्ड'),
  'Vaccines': ('ಲಸಿಕೆಗಳು', 'टीके'),
  'Growth': ('ಬೆಳವಣಿಗೆ', 'बढ़त'),
  'Milestones': ('ಮೈಲಿಗಲ್ಲುಗಳು', 'विकास के पड़ाव'),
  'Bookings': ('ಬುಕಿಂಗ್‌ಗಳು', 'बुकिंग'),
  'Orders': ('ಆರ್ಡರ್‌ಗಳು', 'ऑर्डर'),
  'Settings': ('ಸೆಟ್ಟಿಂಗ್‌ಗಳು', 'सेटिंग'),
  'Support': ('ಬೆಂಬಲ', 'सहारा'),
  'Tests & services': ('ಪರೀಕ್ಷೆ ಮತ್ತು ಸೇವೆ', 'जाँच और सेवाएँ'),
  'Pregnancy': ('ಗರ್ಭಾವಸ್ಥೆ', 'गर्भावस्था'),
  'Birth & recovery': ('ಹೆರಿಗೆ ಮತ್ತು ಚೇತರಿಕೆ', 'जन्म और आराम'),
  'Newborn': ('ನವಜಾತ ಶಿಶು', 'नवजात'),
  'Childhood': ('ಬಾಲ್ಯ', 'बचपन'),
  'Growing up': ('ಬೆಳೆಯುವ ವಯಸ್ಸು', 'बड़े होना'),
  'Mother care': ('ತಾಯಿಯ ಆರೈಕೆ', 'माँ की देखभाल'),
  'Newborn care': ('ನವಜಾತ ಆರೈಕೆ', 'नवजात की देखभाल'),
  'Baby & child': ('ಮಗು', 'शिशु और बच्चे'),
  'Bundles': ('ಕಿಟ್‌ಗಳು', 'किट'),
  'Continue': ('ಮುಂದುವರಿಸಿ', 'आगे बढ़ें'),
  'Save': ('ಉಳಿಸಿ', 'सेव करें'),
  'Cancel': ('ರದ್ದುಮಾಡಿ', 'रद्द करें'),
  'Learn': ('ತಿಳಿಯಿರಿ', 'जानें'),
  'Baby diary': ('ಮಗುವಿನ ದಿನಚರಿ', 'शिशु डायरी'),
  'Your health': ('ನಿಮ್ಮ ಆರೋಗ್ಯ', 'आपकी सेहत'),
  'Calendar': ('ಕ್ಯಾಲೆಂಡರ್', 'कैलेंडर'),
  'Patients': ('ರೋಗಿಗಳು', 'मरीज़'),
  'Children': ('ಮಕ್ಕಳು', 'बच्चे'),
  'Earnings': ('ಗಳಿಕೆ', 'कमाई'),
  'Practice': ('ಪ್ರಾಕ್ಟೀಸ್', 'प्रैक्टिस'),
  'Memory book': ('ನೆನಪಿನ ಪುಸ್ತಕ', 'यादों की किताब'),
  'Roadmap': ('ಮಾರ್ಗನಕ್ಷೆ', 'रोडमैप'),
  'Open the roadmap': ('ಮಾರ್ಗನಕ್ಷೆ ತೆರೆಯಿರಿ', 'रोडमैप खोलें'),
  'You are here': ('ನೀವು ಇಲ್ಲಿದ್ದೀರಿ', 'आप यहाँ हैं'),
  'Products': ('ಉತ್ಪನ್ನಗಳು', 'उत्पाद'),
};

/// Every translated word, for the language review.
Map<String, (String, String)> get translated => _words;
