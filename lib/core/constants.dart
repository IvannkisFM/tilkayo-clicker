abstract final class GameConstants {
  static const catAsset = 'assets/images/tilkayo_cat.png';
  static const christmasSkinId = 'christmas';
  static const defaultSkin = 'default';
  static const fontFamily = 'VippClass';
  static const fontFamilyFallback = 'Nunito';
  static const appVersion = '0.2.0';
  static const minAppHitSize = 48.0;
  static const maxNameLength = 16;

  static const saveKey = 'game_state_v1';
  static const saveVersion = 1;
  static const saveDebounce = Duration(seconds: 1);
  static const saveCheckpoint = Duration(seconds: 5);

  static const startingCoins = 0.0;
  static const startingTopazes = 0;
  static const coinsPerTopaz = 3000;
  static const exchangeSingle = 1;
  static const exchangeBulk = 10;
  static const exchangeMax = -1;
  static const maxTopazBalance = 0x7fffffffffffffff;

  static const xpThresholds = [
    0,
    100,
    300,
    600,
    1000,
    1500,
    2200,
    3000,
    4000,
    5500
  ];
  static const maxLevel = 10;
  static const firstUpgradeTaps = 150;
  static const levelUpNotice = Duration(seconds: 5);

  static const tapPower = 'tap_power';
  static const critClaw = 'crit_claw';
  static const autoPaw = 'auto_paw';
  static const coinCollar = 'coin_collar';
  static const warmBlanket = 'warm_blanket';
  static const purrMult = 'purr_mult';
  static const sharpClaw = 'sharp_claw';
  static const cozyBed = 'cozy_bed';
  static const buffClock = 'buff_clock';
  static const legendaryPurr = 'legendary_purr';

  // (Уровень открытия, цена, рост цены, предел прокачки), по порядку открытия.
  static const upgrades = <String, (int, int, double, int)>{
    tapPower: (1, 150, 1.20, 100),
    critClaw: (2, 800, 1.65, 20),
    autoPaw: (3, 600, 1.22, 100),
    coinCollar: (4, 3000, 1.80, 10),
    warmBlanket: (5, 6000, 1.80, 10),
    purrMult: (6, 10000, 2.20, 15),
    sharpClaw: (7, 15000, 2.00, 10),
    cozyBed: (8, 20000, 2.60, 5),
    buffClock: (9, 25000, 2.60, 10),
    legendaryPurr: (10, 35000, 2.80, 5),
  };

  static const baseTap = 1.0;
  static const tapPowerPerLevel = 1.0;
  static const baseCritChance = 0.05;
  static const critChancePerLevel = 0.02;
  static const maxCritChance = 0.45;
  static const baseCritMultiplier = 5;
  static const critMultiplierPerLevel = 1;
  static const autoCoinsPerLevel = 1.0;
  static const collarBonusPerLevel = 0.15;
  static const purrMultiplierPerLevel = 1.10;
  static const legendaryMultiplierPerLevel = 1.25;
  static const tickInterval = Duration(milliseconds: 100);
  static const maxTickDelta = Duration(seconds: 1);

  static const baseOfflineEfficiency = 0.5;
  static const offlineEfficiencyPerLevel = 0.05;
  static const maxOfflineEfficiency = 1.0;
  static const baseOfflineHours = 8;
  static const offlineHoursPerLevel = 2;
  static const offlineDialogThreshold = Duration(minutes: 1);

  static const goldenPaw = 'golden_paw';
  static const purrStorm = 'purr_storm';
  static const luckyWhisker = 'lucky_whisker';
  static const goldenPawMultiplier = 10;
  static const purrStormMultiplier = 3;
  static const buffDurationPerLevel = 0.10;
  static const maxBuffDuration = Duration(minutes: 30);
  static const buffs = <String, (int, Duration)>{
    goldenPaw: (10, Duration(seconds: 60)),
    purrStorm: (20, Duration(seconds: 300)),
    luckyWhisker: (30, Duration(seconds: 30)),
  };

  // Скины Тилкайо: id -> (файл, редкость, участвует в роллах).
  static const skinCommon = 'common';
  static const skinUncommon = 'uncommon';
  static const skinEpic = 'epic';
  static const skinLegendary = 'legendary';
  static const skinEvent = 'event';
  static const skins = <String, (String, String, bool)>{
    defaultSkin: ('assets/skins/default.png', skinCommon, false),
    'fried': ('assets/skins/fried.png', skinCommon, true),
    'schoolboy': ('assets/skins/schoolboy.png', skinCommon, true),
    'spanish': ('assets/skins/spanish.png', skinUncommon, true),
    'femboy': ('assets/skins/femboy.png', skinUncommon, true),
    'evangelion': ('assets/skins/evangelion.png', skinUncommon, true),
    'boss': ('assets/skins/boss.png', skinEpic, true),
    'troll_boss': ('assets/skins/troll_boss.png', skinEpic, true),
    'maid': ('assets/skins/maid.png', skinEpic, true),
    'shawarma': ('assets/skins/shawarma.png', skinEpic, true),
    'egoist': ('assets/skins/egoist.png', skinEpic, true),
    'golden_boss': ('assets/skins/golden_boss.png', skinLegendary, true),
    'christmas': ('assets/skins/christmas.png', skinEvent, false),
  };

  // Ролл редкости: цена в топазах и вес выпадения.
  static const rollPrices = <String, int>{
    skinCommon: 10,
    skinUncommon: 20,
    skinEpic: 30,
    skinLegendary: 80,
  };
  static const duplicateRefundPercent = 75;

  // Праздничный скин можно забрать до этой даты включительно (локальное время).
  static const christmasLastDay = '2027-01-01T23:59:59';

  static const maxCps = 20;
  static const autoclickerWindowMs = 1000;
  static const autoclickerBlockSeconds = 10;

  static const warm = 'warm';
  static const mint = 'mint';
  static const lavender = 'lavender';
  static const sunset = 'sunset';
  static const ocean = 'ocean';
  static const night = 'night';
  static const paletteSeeds = <String, int>{
    warm: 0xffb08968,
    mint: 0xff4c8f6b,
    lavender: 0xff7a6bb0,
    sunset: 0xffc4694e,
    ocean: 0xff3a7ca5,
    night: 0xff4a4e8c,
  };

  static const reminderId = 1;
  static const reminderHour = 14;
  static const reminderChannel = 'tilkayo_daily';
  static const notificationIcon = 'ic_notification';
}
