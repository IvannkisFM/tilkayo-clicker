abstract final class GameConstants {
  static const catAsset = 'assets/images/tilkayo_cat.png';
  static const fontFamily = 'Nunito';
  static const appVersion = '1.0.0';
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
  static const catNap = 'cat_nap';
  static const luckyWhisker = 'lucky_whisker';
  static const goldenPawMultiplier = 10;
  static const purrStormMultiplier = 3;
  static const catNapIncomeMinutes = 30;
  static const catNapIncomeTime = Duration(minutes: catNapIncomeMinutes);
  static const buffDurationPerLevel = 0.10;
  static const maxBuffDuration = Duration(minutes: 30);
  static const buffs = <String, (int, Duration)>{
    goldenPaw: (5, Duration(seconds: 60)),
    purrStorm: (10, Duration(seconds: 300)),
    catNap: (8, Duration.zero),
    luckyWhisker: (15, Duration(seconds: 30)),
  };

  static const sparks = 'sparks';
  static const hearts = 'hearts';
  static const bubbles = 'bubbles';
  static const stars = 'stars';
  static const effects = <String, ({int price, bool inTopazes})>{
    sparks: (price: 0, inTopazes: false),
    hearts: (price: 2000, inTopazes: false),
    bubbles: (price: 4000, inTopazes: false),
    stars: (price: 6, inTopazes: true),
  };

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
