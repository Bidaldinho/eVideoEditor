import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

const supportedLocales = <Locale>[
  Locale('en'),
  Locale('ar'),
  Locale('be'),
  Locale('es'),
];

class TranslationService extends StatelessWidget {
  const TranslationService({super.key});

  static const _languages =
      <({String nativeName, String englishName, Locale locale})>[
        (nativeName: 'English', englishName: 'English', locale: Locale('en')),
        (nativeName: 'العربية', englishName: 'Arabic', locale: Locale('ar')),
        (
          nativeName: 'Беларуская',
          englishName: 'Belarusian',
          locale: Locale('be'),
        ),
        (nativeName: 'Español', englishName: 'Spanish', locale: Locale('es')),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Languages'))),
      body: ListView.separated(
        physics: const BouncingScrollPhysics(),
        itemCount: _languages.length,
        separatorBuilder: (_, _) => const Divider(color: Colors.grey),
        itemBuilder: (context, index) {
          final language = _languages[index];
          final isSelected =
              context.locale.languageCode == language.locale.languageCode;

          return ListTile(
            title: Text(
              language.nativeName,
              style: const TextStyle(color: Colors.white),
            ),
            subtitle: Text(
              language.englishName,
              style: const TextStyle(color: Colors.grey),
            ),
            trailing: Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? Colors.lightBlueAccent : Colors.grey,
            ),
            onTap: () async {
              await context.setLocale(language.locale);
              if (context.mounted) Navigator.pop(context);
            },
          );
        },
      ),
    );
  }
}
