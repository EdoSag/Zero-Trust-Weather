// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppL10nHe extends AppL10n {
  AppL10nHe([String locale = 'he']) : super(locale);

  @override
  String get appTitle => 'ZT Weather';

  @override
  String get settingsTooltip => 'הגדרות';

  @override
  String get placesTooltip => 'מקומות';

  @override
  String get refreshTooltip => 'רענון';

  @override
  String get welcomeTitle => 'מזג אוויר בלי המיקום שלך';

  @override
  String get welcomeBody =>
      'ZT Weather אף פעם לא שואלת על המיקום שלך. בוחרים יישוב לפי שם, והיא מציגה את התחזית שלו.';

  @override
  String get welcomeSends =>
      'רק המקום שנבחר, מעוגל לקילומטר בערך, נשלח לשירות מזג האוויר. בלי חשבון, בלי פרסומות, ושום דבר לא רץ ברקע.';

  @override
  String get addPlace => 'הוספת מקום';

  @override
  String get loading => 'מביא את התחזית…';

  @override
  String get failedUnreachable =>
      'לא ניתן היה להגיע לשירות מזג האוויר. כדאי לבדוק את החיבור ולנסות שוב.';

  @override
  String get failedBusy =>
      'שירות מזג האוויר לא מקבל כרגע בקשות נוספות מהרשת הזו. אפשר לנסות שוב בעוד זמן מה.';

  @override
  String get failedBadAnswer =>
      'שירות מזג האוויר שלח תשובה ש-ZT Weather לא הצליחה לקרוא. אפשר לנסות שוב מאוחר יותר.';

  @override
  String get tryAgain => 'ניסיון חוזר';

  @override
  String keptUnreachable(String when) {
    return 'אין חיבור לשירות מזג האוויר. התחזית הזו היא מ-$when.';
  }

  @override
  String keptBusy(String when) {
    return 'שירות מזג האוויר לא מקבל כרגע בקשות נוספות. התחזית הזו היא מ-$when.';
  }

  @override
  String keptBadAnswer(String when) {
    return 'לא ניתן היה לקרוא את התחזית החדשה. התחזית הזו היא מ-$when.';
  }

  @override
  String updatedAt(String when) {
    return 'עודכן $when';
  }

  @override
  String dayAndTime(String day, String time) {
    return '$day, $time';
  }

  @override
  String get nowGone =>
      'בתחזית שנשמרה בטלפון אין שעה שמתאימה לעכשיו. אפשר לרענן כשיש חיבור.';

  @override
  String feelsLike(String temperature) {
    return 'מרגיש כמו $temperature';
  }

  @override
  String highLow(String high, String low) {
    return 'מקסימום $high · מינימום $low';
  }

  @override
  String skyAndChance(String sky, String percent) {
    return '$sky · $percent';
  }

  @override
  String get sectionHours => '24 השעות הקרובות';

  @override
  String get sectionDetails => 'היום';

  @override
  String get sectionDays => 'הימים הקרובים';

  @override
  String get today => 'היום';

  @override
  String get tomorrow => 'מחר';

  @override
  String get now => 'עכשיו';

  @override
  String get wind => 'רוח';

  @override
  String gusts(String speed) {
    return 'משבים עד $speed';
  }

  @override
  String get humidity => 'לחות';

  @override
  String get precipitation => 'גשם ושלג';

  @override
  String chanceOf(String percent) {
    return 'סיכוי של $percent';
  }

  @override
  String get uvIndex => 'מדד קרינה (UV)';

  @override
  String get sunrise => 'זריחה';

  @override
  String get sunset => 'שקיעה';

  @override
  String valueWithUnit(String value, String unit) {
    return '$value $unit';
  }

  @override
  String get unitKmh => 'קמ״ש';

  @override
  String get unitMs => 'מ׳ לשנייה';

  @override
  String get unitMph => 'מייל לשעה';

  @override
  String get unitKnots => 'קשר';

  @override
  String get unitMm => 'מ״מ';

  @override
  String get unitInch => 'אינץ׳';

  @override
  String get windFromN => 'מכיוון צפון';

  @override
  String get windFromNE => 'מכיוון צפון-מזרח';

  @override
  String get windFromE => 'מכיוון מזרח';

  @override
  String get windFromSE => 'מכיוון דרום-מזרח';

  @override
  String get windFromS => 'מכיוון דרום';

  @override
  String get windFromSW => 'מכיוון דרום-מערב';

  @override
  String get windFromW => 'מכיוון מערב';

  @override
  String get windFromNW => 'מכיוון צפון-מערב';

  @override
  String dataBy(String source) {
    return 'נתוני מזג האוויר: $source';
  }

  @override
  String get skyClear => 'שמיים בהירים';

  @override
  String get skyMainlyClear => 'בהיר ברובו';

  @override
  String get skyPartlyCloudy => 'מעונן חלקית';

  @override
  String get skyOvercast => 'מעונן';

  @override
  String get skyFog => 'ערפל';

  @override
  String get skyRimeFog => 'ערפל קופא';

  @override
  String get skyDrizzleLight => 'טפטוף קל';

  @override
  String get skyDrizzle => 'טפטוף';

  @override
  String get skyDrizzleDense => 'טפטוף חזק';

  @override
  String get skyFreezingDrizzleLight => 'טפטוף קופא קל';

  @override
  String get skyFreezingDrizzleDense => 'טפטוף קופא חזק';

  @override
  String get skyRainLight => 'גשם קל';

  @override
  String get skyRain => 'גשם';

  @override
  String get skyRainHeavy => 'גשם חזק';

  @override
  String get skyFreezingRainLight => 'גשם קופא קל';

  @override
  String get skyFreezingRainHeavy => 'גשם קופא חזק';

  @override
  String get skySnowLight => 'שלג קל';

  @override
  String get skySnow => 'שלג';

  @override
  String get skySnowHeavy => 'שלג כבד';

  @override
  String get skySnowGrains => 'גרגירי שלג';

  @override
  String get skyShowersLight => 'ממטרים קלים';

  @override
  String get skyShowers => 'ממטרים';

  @override
  String get skyShowersViolent => 'ממטרים עזים';

  @override
  String get skySnowShowersLight => 'ממטרי שלג קלים';

  @override
  String get skySnowShowersHeavy => 'ממטרי שלג כבדים';

  @override
  String get skyThunderstorm => 'סופת רעמים';

  @override
  String get skyThunderstormHail => 'סופת רעמים עם ברד';

  @override
  String get skyThunderstormHeavyHail => 'סופת רעמים עם ברד כבד';

  @override
  String get skyUnknown => 'אין תיאור';

  @override
  String get placesTitle => 'מקומות';

  @override
  String get searchHint => 'חיפוש יישוב';

  @override
  String get searchClear => 'ניקוי החיפוש';

  @override
  String get searchNote =>
      'מה שמקלידים כאן נשלח לשירות מזג האוויר כדי למצוא את המקום. אין שימוש במיקום שלך.';

  @override
  String get searchMin => 'יש להקליד לפחות שתי אותיות.';

  @override
  String get searchNone => 'לא נמצא מקום בשם הזה.';

  @override
  String get searchResults => 'תוצאות החיפוש';

  @override
  String get yourPlaces => 'המקומות שלך';

  @override
  String get noPlaces => 'עדיין אין מקומות. מחפשים יישוב כדי להוסיף אותו.';

  @override
  String removePlace(String name) {
    return 'הסרת $name';
  }

  @override
  String placeRemoved(String name) {
    return '$name הוסר מהרשימה';
  }

  @override
  String get undo => 'ביטול';

  @override
  String get placeShown => 'מוצג במסך הראשי';

  @override
  String get unitTemperature => 'טמפרטורה';

  @override
  String get unitWind => 'מהירות רוח';

  @override
  String get unitPrecipitation => 'גשם ושלג';

  @override
  String get celsius => 'צלזיוס (°C)';

  @override
  String get fahrenheit => 'פרנהייט (°F)';

  @override
  String get windKmh => 'קילומטרים לשעה';

  @override
  String get windMs => 'מטרים לשנייה';

  @override
  String get windMph => 'מיילים לשעה';

  @override
  String get windKnots => 'קשרים';

  @override
  String get precipitationMm => 'מילימטרים';

  @override
  String get precipitationInch => 'אינצ׳ים';

  @override
  String get whatSends => 'מה ZT Weather שולחת';

  @override
  String get whatSendsHint => 'כל מה שיוצא מהטלפון הזה, ומה שנשאר בו';

  @override
  String get sendsIntro =>
      'ל-ZT Weather אין חשבון, אין בה פרסומות והיא אף פעם לא מבקשת את המיקום שלך. היא משתמשת באינטרנט רק כשהיא פתוחה, ורק למה שמפורט כאן.';

  @override
  String get sendsForecastTitle => 'התחזית';

  @override
  String sendsForecast(String source) {
    return 'כשפותחים את האפליקציה או מרעננים, היא מבקשת מ-$source את התחזית של המקום שעל המסך. הבקשה כוללת את המקום הזה, מעוגל לקילומטר בערך, ושום דבר עליך או על הטלפון. גם היחידות שנבחרו לא נשלחות: כל בקשה מבקשת את אותו הדבר. תחזית שגילה פחות מ-30 דקות לא מתבקשת שוב.';
  }

  @override
  String get sendsSearchTitle => 'חיפוש מקום';

  @override
  String sendsSearch(String source) {
    return 'בזמן חיפוש מקום, האותיות שהוקלדו ושפת האפליקציה נשלחות אל $source, שמחזיר את המקומות המתאימים.';
  }

  @override
  String get sendsAddressTitle => 'כתובת האינטרנט שלך';

  @override
  String sendsAddress(String source) {
    return 'כמו כל שרת, $source רואה את כתובת האינטרנט שממנה מגיעה הבקשה, וזו יכולה להראות בערך איפה החיבור שלך. לפי $source, הרישומים שלו נמחקים אחרי 90 יום ולא מועברים לאף אחד. VPN מסתיר את הכתובת, אם יש לך כזה.';
  }

  @override
  String get sendsStaysTitle => 'מה נשאר בטלפון הזה';

  @override
  String get sendsStays =>
      'רשימת המקומות, היחידות שנבחרו והתחזית האחרונה של כל מקום. הם נשמרים באחסון המוגן של הטלפון, והאפליקציה לא שולחת אותם לשום מקום.';

  @override
  String get sendsUpdates =>
      'מלבד מזג האוויר: כשפותחים את ההגדרות, האפליקציה שואלת את GitHub אם יצאה גרסה חדשה של ZT Weather. \"בדיקת עדכונים\" בהגדרות מכבה את זה.';

  @override
  String sendsCredit(String source) {
    return 'נתוני מזג האוויר: $source, ברישיון CC BY 4.0. חיפוש המקומות מבוסס על GeoNames.';
  }
}
