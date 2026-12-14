import 'constants.dart';

abstract final class AppStrings {
  static const appName = 'ТилТап';
  static const tabPlay = 'Игра';
  static const tabUpgrades = 'Улучшения';
  static const tabShop = 'Магазин';
  static const settings = 'Настройки';
  static const buy = 'Купить';
  static const max = 'МАКС';
  static const levelMax = 'Максимальный уровень';
  static const open = 'Открыть';
  static const tapHint = 'Погладь кота';
  static const firstUpgradeHint =
      'Можно купить после ${GameConstants.firstUpgradeTaps} тапов';

  static String levelShort(int level) => 'Ур. $level';
  static String levelLong(int level) => 'Уровень $level';
  static String levelProgress(String taps, String threshold) =>
      '$taps / $threshold тапов';
  static String unlockAtLevel(int level) => 'Откроется на уровне $level';
  static String levelUpTitle(int level) => 'Уровень $level!';
  static String levelUpUnlocked(String names) => 'Открыто: $names';
  static String coinsPerSec(String amount) => '+$amount / сек';
  static String incomeLabel(String amount) => 'Доход: ${coinsPerSec(amount)}';
  static String petCat(String name) => 'Погладить $name';
  static String gain(String amount) => '+$amount';

  static String coinAmount(String amount, {int? count}) =>
      '$amount ${count == null ? 'коинов' : _plural(count, 'коин', 'коина', 'коинов')}';

  static String topazAmount(String amount, {int? count}) =>
      '$amount ${count == null ? 'топазов' : _plural(count, 'топаз', 'топаза', 'топазов')}';

  static String _plural(int count, String one, String few, String many) {
    final lastTwo = count.abs() % 100;
    if (lastTwo >= 11 && lastTwo <= 14) return many;
    return switch (lastTwo % 10) {
      1 => one,
      2 || 3 || 4 => few,
      _ => many,
    };
  }

  static const upgradeNames = <String, String>{
    GameConstants.tapPower: 'Мягкие лапки',
    GameConstants.critClaw: 'Удачная лапка',
    GameConstants.autoPaw: 'Автолапка',
    GameConstants.coinCollar: 'Монетный ошейник',
    GameConstants.warmBlanket: 'Тёплый плед',
    GameConstants.purrMult: 'Мурчащий множитель',
    GameConstants.sharpClaw: 'Острые коготки',
    GameConstants.cozyBed: 'Уютная лежанка',
    GameConstants.buffClock: 'Часы Тилкайо',
    GameConstants.legendaryPurr: 'Легендарное мурчание',
  };
  static String upgradePreview(int level, String current, String next) =>
      '${levelShort(level)} · $current → $next';
  static String coinsPerTap(int amount) =>
      '${coinAmount('$amount', count: amount)} за тап';
  static String critChance(int percent) => '$percent% шанс крита';
  static String autoUpgrade(String amount) => '$amount / сек';
  static String tapBonus(int percent) => '+$percent% за тап';
  static String offlineEfficiency(int percent) => '$percent% оффлайн';
  static String incomeMultiplier(String amount) => 'x$amount к доходу';
  static String critMultiplier(int amount) => 'x$amount крит';
  static String offlineHours(int hours) => '$hours ч оффлайн';
  static String durationBonus(int percent) => '+$percent% времени';

  static const exchangeSection = 'Обмен';
  static const exchangeTitle = 'Обмен коинов на топазы';
  static const exchangeRate = '${GameConstants.coinsPerTopaz} коинов = 1 топаз';
  static String exchangeBalance(String balance) => 'Баланс: $balance';
  static String exchanged(int amount) => 'Получено топазов: $amount';

  static const buffsTitle = 'Баффы';
  static const buffActivate = 'Активировать';
  static const buffExtend = 'Продлить';
  static const buffActive = 'Активно';
  static const buffNames = <String, String>{
    GameConstants.goldenPaw: 'Золотая лапка',
    GameConstants.purrStorm: 'Мурчащий шторм',
    GameConstants.luckyWhisker: 'Удача Тилкайо',
  };
  static const buffDescriptions = <String, String>{
    GameConstants.goldenPaw:
        'x${GameConstants.goldenPawMultiplier} коинов за тап',
    GameConstants.purrStorm:
        'x${GameConstants.purrStormMultiplier} ко всему доходу: тап и авто',
    GameConstants.luckyWhisker: '100% шанс крита',
  };
  static String buffTimeLeft(String time) => '$buffActive · $time';
  static String buffChip(String name, String timer) => '$name · $timer';

  static const tabSkins = 'Скины';
  static const skinsTitle = 'Скины Тилкайо';
  static const rollSection = 'Ролл скина';
  static const skinsCollection = 'Коллекция';
  static const rollButton = 'Крутить';
  static const rollAgain = 'Крутить ещё';
  static const close = 'Закрыть';
  static const rarityNames = <String, String>{
    GameConstants.skinCommon: 'Обычный',
    GameConstants.skinUncommon: 'Необычный',
    GameConstants.skinEpic: 'Эпический',
    GameConstants.skinLegendary: 'Легендарный',
    GameConstants.skinEvent: 'Праздничный',
  };
  static const skinNames = <String, String>{
    GameConstants.defaultSkin: 'Классический',
    'fried': 'Жареный',
    'schoolboy': 'Школьник',
    'spanish': 'Испанский колонизатор',
    'femboy': 'Фембой',
    'evangelion': 'Евангелион',
    'boss': 'Босс',
    'troll_boss': 'Тролль босс',
    'maid': 'Горничная',
    'shawarma': 'Шаурма',
    'egoist': 'Эгоист',
    'golden_boss': 'Золотой босс',
    'christmas': 'Рождественский',
  };
  static String rollResult(String skin) => 'Выпал: $skin!';
  static String rollRefund(int amount) =>
      'Дубликат: возвращено $amount ${_plural(amount, 'топаз', 'топаза', 'топазов')} (${GameConstants.duplicateRefundPercent}%)';
  static const christmasClaim = 'Забрать';
  static const christmasGone = 'Раздача закончилась 2 января';
  static const christmasUntil = 'Бесплатно до 2 января';

  static const catNameLabel = 'Имя кота';
  static const catNameHint = 'Тилкайо';
  static const nameSaved = 'Имя сохранено';
  static const save = 'Сохранить';
  static const themeTitle = 'Тема';
  static const themeLight = 'Светлая';
  static const themeDark = 'Тёмная';
  static const themeSystem = 'Как в системе';
  static const paletteNames = <String, String>{
    GameConstants.warm: 'Тёплая шёрстка',
    GameConstants.mint: 'Мята',
    GameConstants.lavender: 'Лаванда',
    GameConstants.sunset: 'Закат',
    GameConstants.ocean: 'Океан',
    GameConstants.night: 'Ночной кот',
  };
  static const notificationsTitle =
      'Напоминать в ${GameConstants.reminderHour}:00';
  static const notificationsExplanation =
      'Тилкайо напомнит о себе, если ты ещё не заходил в этот день.';
  static const notificationsDisabled =
      'Разреши уведомления для ТилТапа в настройках Android.';
  static const hapticsTitle = 'Тактильность';
  static const resetTitle = 'Сбросить прогресс';
  static const resetBody = 'Весь прогресс будет удалён. Это нельзя отменить.';
  static const resetConfirm = 'Сбросить';
  static const cancel = 'Отмена';
  static const aboutTitle = 'О приложении';
  static const aboutBody = 'Сделано с любовью к Тилкайо 🐾';
  static const version = 'Версия ${GameConstants.appVersion}';

  static const offlineTitle = 'Тилкайо скучал';
  static String offlineBody(String duration) => 'Пока тебя не было: $duration';
  static String offlineTime(int hours, String minutes) =>
      '$hours ч $minutes мин';
  static String offlineEarned(String amount) => '+$amount коинов';
  static const offlineCollect = 'Забрать';
  static const onboardingTitle = 'Как зовут твоего Тилкайо?';
  static const continueLabel = 'Продолжить';

  static const crit = 'КРИТ!';
  static const autoclickerTitle = 'АГА, ПОПАЛСЯ!';
  static const autoclickerBody = 'АВТОКЛИКЕР ЯБАНЫЙ, СТОЯТЬ!';
  static const autoclickerHint = 'Тилкайо не любит, когда его гладят быстрее '
      '${GameConstants.maxCps} раз в секунду. Постой в углу '
      '${GameConstants.autoclickerBlockSeconds} секунд.';
  static String autoclickerWait(int seconds) => 'Стоять… $seconds';
  static const autoclickerRelease = 'Ладно, я не автокликер';

  static const pushChannel = 'Тилкайо скучает';
  static const pushTitle = 'Тилкайо скучает 🐾';
  static String pushBody(String name) =>
      'Твой Тилкайо «$name» скучает по тебе. Загляни хотя бы на минуту, чтобы он не грустил.';
}
