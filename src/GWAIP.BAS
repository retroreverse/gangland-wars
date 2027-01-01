' ============================================================================
' GWAIP.BAS - Gangland Wars v3.7 Artificial Intelligence Players (AIP) Module
'
' Supports two modes:
'   GWAIP INSTALL  - Adds 10 computer-controlled gang leaders (AIP1..AIP10)
'                    from NAMES.TXT into PLAYER.DAT.
'   GWAIP          - Runs daily AI turns for 6 randomly selected AIP players
'                    (excluding 4 random skip indices), handling equipment
'                    upgrades, leveling, Gangland Boss visits, recruiting,
'                    store robberies, street punk fights, and gang leader
'                    battles with mail notifications.
'
' Compiler: Microsoft QuickBASIC 4.5 (BC /O /X /C:512)
' Linker:   Microsoft Overlay Linker 3.69
'           (LINK /EXEPACK /NOE GWAIP+FILEEXIS+FINDFILE,GWAIP.EXE,NUL,QB.LIB+BCOM45.LIB)
' ============================================================================

DECLARE SUB LibDecl01 ()
DECLARE SUB LibDecl02 ()
DECLARE SUB LibDecl03 ()
DECLARE SUB LibDecl04 ()
DECLARE SUB LibDecl05 ()
DECLARE SUB LibDecl06 ()
DECLARE SUB LibDecl07 ()
DECLARE SUB LibDecl08 ()
DECLARE SUB LibDecl09 ()
DECLARE SUB LibDecl10 ()
DECLARE SUB LibDecl11 ()
DECLARE SUB LibDecl12 ()
DECLARE SUB LibDecl13 ()
DECLARE SUB LibDecl14 ()
DECLARE SUB LibDecl15 ()
DECLARE SUB LibDecl16 ()
DECLARE SUB LibDecl17 ()
DECLARE SUB LibDecl18 ()
DECLARE SUB LibDecl19 ()
DECLARE SUB LibDecl20 ()
DECLARE SUB LibDecl21 ()
DECLARE SUB LibDecl22 ()
DECLARE SUB LibDecl23 ()
DECLARE SUB LibDecl24 ()
DECLARE SUB LibDecl25 ()
DECLARE SUB LibDecl26 ()
DECLARE SUB LibDecl27 ()
DECLARE SUB LibDecl28 ()
DECLARE SUB LibDecl29 ()
DECLARE SUB LibDecl30 ()
DECLARE SUB LibDecl31 ()
DECLARE SUB LibDecl32 ()
DECLARE SUB LibDecl33 ()
DECLARE SUB LibDecl34 ()
DECLARE SUB LibDecl35 ()
DECLARE SUB LibDecl36 ()
DECLARE SUB LibDecl37 ()
DECLARE SUB LibDecl38 ()
DECLARE SUB LibDecl39 ()
DECLARE SUB LibDecl40 ()
DECLARE SUB LibDecl41 ()
DECLARE SUB LibDecl42 ()
DECLARE SUB LibDecl43 ()
DECLARE SUB LibDecl44 ()
DECLARE SUB LibDecl45 ()
DECLARE SUB LibDecl46 ()
DECLARE SUB LibDecl47 ()
DECLARE SUB LibDecl48 ()
DECLARE SUB LibDecl49 ()
DECLARE SUB LibDecl50 ()
DECLARE SUB LibDecl51 ()
DECLARE SUB LibDecl52 ()
DECLARE SUB LibDecl53 ()
DECLARE SUB LibDecl54 ()
DECLARE SUB LibDecl55 ()
DECLARE SUB LibDecl56 ()
DECLARE SUB LibDecl57 ()
DECLARE SUB LibDecl58 ()
DECLARE SUB LibDecl59 ()
DECLARE SUB LibDecl60 ()
DECLARE SUB LibDecl61 ()
DECLARE SUB LibDecl62 ()
DECLARE SUB LibDecl63 ()
DECLARE SUB LibDecl64 ()
DECLARE SUB LibDecl65 ()
DECLARE SUB LibDecl66 ()
DECLARE SUB LibDecl67 ()
DECLARE SUB LibDecl68 ()
DECLARE SUB LibDecl69 ()
DECLARE SUB LibDecl70 ()
DECLARE FUNCTION FileExist% (FileSpec$)

ON ERROR GOTO ErrHandler

DoorName$ = "GANGLAND"
TYPE KeyRec
  Pad1    AS STRING * 65
  RegCode AS LONG
  Pad2    AS STRING * 25
END TYPE
DIM KeyData AS KeyRec
100 RegFlag$ = "N"
IF FileExist%("GANGLAND.KEY") THEN
  OPEN "NODE1.cfg" FOR INPUT AS #100
  LINE INPUT #100, CfgDummy$
  LINE INPUT #100, BbsName$
  LINE INPUT #100, SysopFirst$
  LINE INPUT #100, SysopLast$
  LINE INPUT #100, CfgDummy$
  LINE INPUT #100, CfgDummy$
  LINE INPUT #100, CfgDummy$
  LINE INPUT #100, CfgDummy$
  CLOSE #100

  OPEN "GANGLAND.KEY" FOR RANDOM AS #100 LEN = LEN(KeyData)
  GET #100, 1, KeyData
  RegStr$ = RTRIM$(BbsName$) + RTRIM$(SysopFirst$) + " "
  IF SysopLast$ = "" THEN RegStr$ = RTRIM$(RegStr$)
  RegStr$ = RegStr$ + RTRIM$(SysopLast$) + RTRIM$(DoorName$)
  FOR RegIdx% = 1 TO LEN(RegStr$)
    RegSum& = RegSum& + ASC(MID$(RegStr$, RegIdx%, 1))
  NEXT RegIdx%
  RegSum& = RegSum& * RegSum& * 2
  IF KeyData.RegCode = RegSum& THEN RegFlag$ = "Y" ELSE RegFlag$ = "N"
  CLOSE #100
END IF

IF RegFlag$ = "N" THEN
  CLS
  COLOR 9, 0
  LOCATE 5, 1
  PRINT "Sorry...AIP only works with REGISTERED VERSIONS of GANGLAND WARS!"
  KILL "gangland.key"
  COLOR 7, 0
  END
END IF

TYPE PlayerRec
  RealName     AS STRING * 30
  GangAlias    AS STRING * 20
  MailNum      AS INTEGER
  BossVisits   AS INTEGER
  LastPlayed   AS STRING * 10
  Experience   AS LONG
  Bank         AS LONG
  PunkFights   AS INTEGER
  StoreRobs    AS INTEGER
  Health       AS INTEGER
  Money        AS LONG
  PlayerFights AS INTEGER
  Level        AS INTEGER
  GangMembers  AS INTEGER
  WeaponName   AS STRING * 21
  WeaponNum    AS SINGLE
  WeaponSell   AS LONG
  Offense      AS INTEGER
  DefenseName  AS STRING * 18
  DefenseNum   AS SINGLE
  DefenseSell  AS LONG
  Defense      AS INTEGER
  Dead         AS STRING * 1
  PadA         AS STRING * 2
  BossSeen     AS STRING * 1
  IsAip        AS STRING * 1
  DaysInactive AS INTEGER
END TYPE

TYPE WeaponRec
  ItemName  AS STRING * 20
  BuyPrice  AS LONG
  SellPrice AS LONG
  Strength  AS INTEGER
END TYPE

TYPE ProtectRec
  ItemName  AS STRING * 20
  BuyPrice  AS LONG
  SellPrice AS LONG
  Strength  AS INTEGER
END TYPE

DIM Player AS PlayerRec
DIM Weapon AS WeaponRec
DIM Protect AS ProtectRec

IF RTRIM$(UCASE$(COMMAND$)) = "INSTALL" THEN
  CLS
  LOCATE 1, 1
  COLOR 9
  PRINT "GANGLAND WARS Artificial Intelligence Players"
  COLOR 9, 0
  LOCATE 3, 1
  PRINT "Installing Artificial Intelligence Players..."
  SLEEP 1
  PRINT "Reading Game Configuration..."
  SLEEP 1

  CfgFile% = FREEFILE
  OPEN "node1.cfg" FOR INPUT SHARED AS #CfgFile%
  INPUT #CfgFile%, CfgDummy$
  INPUT #CfgFile%, CfgDummy$
  INPUT #CfgFile%, CfgDummy$
  INPUT #CfgFile%, CfgDummy$
  INPUT #CfgFile%, MaxPunkFights%
  INPUT #CfgFile%, MaxPlayerFights%
  INPUT #CfgFile%, MaxBossVisits%
  INPUT #CfgFile%, CfgDummy$
  CLOSE #CfgFile%

  NamesFile% = FREEFILE
  OPEN "names.txt" FOR INPUT AS #NamesFile%
  AipNum% = 1
  DispRow% = 6
  DO WHILE AipNum% < 11
    LINE INPUT #NamesFile%, AipAlias$
    CfgFile% = FREEFILE
    OPEN "umn.dat" FOR INPUT LOCK READ WRITE AS #CfgFile%
    INPUT #CfgFile%, NextMailNum%
    CLOSE #CfgFile%

    CfgFile% = FREEFILE
    OPEN "umn.dat" FOR OUTPUT LOCK READ WRITE AS #CfgFile%
    PRINT #CfgFile%, NextMailNum% + 1
    CLOSE #CfgFile%

    Player.RealName = "AIP" + LTRIM$(STR$(AipNum%))
    Player.GangAlias = RTRIM$(AipAlias$)
    Player.MailNum = NextMailNum%
    Player.LastPlayed = DATE$
    Player.Experience = 100
    Player.Money = 1000
    Player.Bank = 0
    Player.Health = 100
    Player.Level = 1
    Player.GangMembers = 0
    Player.WeaponName = "Nothing"
    Player.WeaponNum = 0
    Player.Offense = 100
    Player.DefenseName = "Nothing"
    Player.DefenseNum = 0
    Player.Defense = 100
    Player.WeaponSell = 0
    Player.DefenseSell = 0
    Player.BossSeen = "N"
    Player.LastPlayed = DATE$
    Player.Dead = "N"
    Player.Health = 100
    Player.DaysInactive = 0
    Player.StoreRobs = 2
    Player.PunkFights = MaxPunkFights%
    Player.PlayerFights = MaxPlayerFights%
    Player.BossVisits = MaxBossVisits%

    CfgFile% = FREEFILE
    OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #CfgFile% LEN = LEN(Player)
    NumPlayers% = LOF(CfgFile%) / LEN(Player)
    PUT #CfgFile%, NumPlayers% + 1, Player
    CLOSE #CfgFile%

    LOCATE DispRow%, 5
    COLOR 11, 0
    PRINT "Adding Artificial Intelligence Player"
    LOCATE DispRow%, 43
    COLOR 15, 0
    PRINT RTRIM$(AipAlias$)
    SLEEP 1
    DispRow% = DispRow% + 1
    AipNum% = AipNum% + 1
  LOOP

  COLOR 9, 0
  LOCATE DispRow% + 1, 1
  PRINT "10 Artificial Intelligence Players added to the game..."
  CLOSE #NamesFile%
  COLOR 7, 0
  END
END IF

RecIdx% = 1
NamesFile% = FREEFILE
OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #NamesFile% LEN = LEN(Player)
TargetAip$ = "AIP1"
NumPlayers% = LOF(NamesFile%) \ LEN(Player)
FoundAip$ = "N"
FOR RecIdx% = 1 TO NumPlayers%
  GET #NamesFile%, RecIdx%, Player
  IF INSTR(UCASE$(RTRIM$(Player.RealName)), UCASE$(RTRIM$(TargetAip$))) > 0 THEN
    FoundAip$ = "Y"
    EXIT FOR
  END IF
NEXT RecIdx%
CLOSE #NamesFile%

IF FoundAip$ = "N" THEN
  CLS
  LOCATE 1, 1
  COLOR 12, 0
  PRINT "Please run GWAIP INSTALL before running GWAIP"
  COLOR 7, 0
  END
END IF

CLS
LOCATE 1, 1
COLOR 9, 0
PRINT "GANGLAND WARS Daily Artificial Intelligence Players Play"
COLOR 11, 0
LOCATE 3, 1
PRINT "     Randomizing AIP's Who Play Today..."

RANDOMIZE TIMER
Skip1% = INT(RND * 10) + 1
Skip2% = Skip1%
DO WHILE Skip2% = Skip1%
  Skip2% = INT(RND * 10) + 1
LOOP
Skip3% = Skip2%
DO UNTIL Skip3% <> Skip2% AND Skip3% <> Skip1%
  Skip3% = INT(RND * 10) + 1
LOOP
Skip4% = Skip3%
DO UNTIL Skip4% <> Skip3% AND Skip4% <> Skip2% AND Skip4% <> Skip1%
  Skip4% = INT(RND * 10) + 1
LOOP

PRINT "     Checking Game Configuration..."
CfgFile% = FREEFILE
OPEN "node1.cfg" FOR INPUT SHARED AS #CfgFile%
INPUT #CfgFile%, CfgDummy$
INPUT #CfgFile%, CfgDummy$
INPUT #CfgFile%, CfgDummy$
INPUT #CfgFile%, CfgDummy$
INPUT #CfgFile%, MaxPunkFights%
INPUT #CfgFile%, MaxPlayerFights%
INPUT #CfgFile%, MaxBossVisits%
INPUT #CfgFile%, CfgDummy$
CLOSE #CfgFile%

PRINT "     Deleting Old AIP Mail..."
AipNum% = 1
RecIdx% = 1
NamesFile% = FREEFILE
OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #NamesFile% LEN = LEN(Player)
DO WHILE AipNum% < 11
  TargetAip$ = "AIP" + LTRIM$(STR$(AipNum%))
  GET #NamesFile%, RecIdx%, Player
  IF INSTR(UCASE$(RTRIM$(Player.RealName)), UCASE$(RTRIM$(TargetAip$))) > 0 THEN
    CHDIR "MAIL"
    CfgFile% = FREEFILE
    OPEN "m" + LTRIM$(STR$(Player.MailNum)) + ".dat" FOR OUTPUT LOCK READ WRITE AS #CfgFile%
    CLOSE #CfgFile%
    KILL "m" + LTRIM$(STR$(Player.MailNum)) + ".dat"
    CHDIR ".."
    AipNum% = AipNum% + 1
  END IF
  RecIdx% = RecIdx% + 1
LOOP
CLOSE #NamesFile%

PRINT "     Setting Up What They Can Do For Today..."
AipNum% = 1
RecIdx% = 1
NamesFile% = FREEFILE
OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #NamesFile% LEN = LEN(Player)
DO WHILE AipNum% < 11
  TargetAip$ = "AIP" + LTRIM$(STR$(AipNum%))
  GET #NamesFile%, RecIdx%, Player
  IF INSTR(UCASE$(RTRIM$(Player.RealName)), UCASE$(RTRIM$(TargetAip$))) > 0 THEN
    Player.StoreRobs = 2
    Player.PunkFights = MaxPunkFights%
    Player.PlayerFights = MaxPlayerFights%
    Player.BossVisits = MaxBossVisits%
    Player.Health = 100
    Player.Dead = "N"
    Player.LastPlayed = DATE$
    Player.DaysInactive = 0
    PUT #NamesFile%, RecIdx%, Player
    AipNum% = AipNum% + 1
  END IF
  RecIdx% = RecIdx% + 1
LOOP
CLOSE #NamesFile%

PRINT "     Buying & Selling Weapons & Defense..."
AipNum% = 1
RecIdx% = 1
NamesFile% = FREEFILE
OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #NamesFile% LEN = LEN(Player)
DO WHILE AipNum% < 11
  GOSUB SkipInactiveAip
  TargetAip$ = "AIP" + LTRIM$(STR$(AipNum%))
  GET #NamesFile%, RecIdx%, Player
  IF INSTR(UCASE$(RTRIM$(Player.RealName)), UCASE$(RTRIM$(TargetAip$))) > 0 THEN
    NextDef% = Player.DefenseNum + 1
    IF NextDef% > 5 THEN
      NextDef% = 5
    END IF
    CfgFile% = FREEFILE
    OPEN "protect.dat" FOR RANDOM SHARED AS #CfgFile% LEN = LEN(Protect)
    GET #CfgFile%, NextDef%, Protect
    CLOSE #CfgFile%
    IF Player.Money + Player.DefenseSell >= Protect.BuyPrice THEN
      Player.Money = Player.Money + Player.DefenseSell
      Player.Money = Player.Money - Protect.BuyPrice
      GOSUB ClampStats
      Player.DefenseNum = NextDef%
      Player.DefenseName = Protect.ItemName
      Player.DefenseSell = Protect.SellPrice
      Player.Defense = Player.Defense + Protect.Strength
    END IF

    NextWeap% = Player.WeaponNum + 1
    IF NextWeap% > 5 THEN
      NextWeap% = 5
    END IF
    CfgFile% = FREEFILE
    OPEN "weapons.dat" FOR RANDOM SHARED AS #CfgFile% LEN = LEN(Weapon)
    GET #CfgFile%, NextWeap%, Weapon
    CLOSE #CfgFile%
    IF Player.Money + Player.WeaponSell >= Weapon.BuyPrice THEN
      Player.Money = Player.Money + Player.WeaponSell
      Player.Money = Player.Money - Weapon.BuyPrice
      GOSUB ClampStats
      Player.WeaponNum = UnusedWeapNum%   ' (sic) original assigns unassigned INTEGER
      Player.WeaponName = Weapon.ItemName
      Player.WeaponSell = Weapon.SellPrice
      Player.Offense = Player.Offense + Weapon.Strength
    END IF
    PUT #NamesFile%, RecIdx%, Player
    AipNum% = AipNum% + 1
  END IF
  RecIdx% = RecIdx% + 1
  Player.DefenseNum = 0
  Player.WeaponNum = 0
LOOP
CLOSE #NamesFile%

PRINT "     Taking Gang to Next Level?..."
AipNum% = 1
RecIdx% = 1
NamesFile% = FREEFILE
OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #NamesFile% LEN = LEN(Player)
DO WHILE AipNum% < 11
  GOSUB SkipInactiveAip
  TargetAip$ = "AIP" + LTRIM$(STR$(AipNum%))
  GET #NamesFile%, RecIdx%, Player
  IF INSTR(UCASE$(RTRIM$(Player.RealName)), UCASE$(RTRIM$(TargetAip$))) > 0 THEN
    ReqExp& = 10000
    IF Player.Level > 1 THEN
      ExtraExp& = (30000 * Player.Level) - 30000
      ReqExp& = ReqExp& + ExtraExp&
    END IF
    NeedExp& = ReqExp& - Player.Experience
    IF NeedExp& <= 0 THEN
      NeedExp& = 0
    END IF
    ReqMoney& = ReqExp&
    NeedMoney& = ReqMoney& - Player.Money
    IF NeedMoney& <= 0 THEN
      NeedMoney& = 0
    END IF
    IF Player.Level < 10 AND NeedMoney& = 0 AND NeedExp& = 0 THEN
      Player.Level = Player.Level + 1
      Player.Money = Player.Money - 10000
      GOSUB ClampStats
      Player.Offense = Player.Offense + 100
      Player.Defense = Player.Defense + 100
      Player.Experience = Player.Experience + 1000
      PUT #NamesFile%, RecIdx%, Player
    END IF
    AipNum% = AipNum% + 1
  END IF
  RecIdx% = RecIdx% + 1
LOOP
CLOSE #NamesFile%

PRINT "     Visiting the Gangland Boss..."
AipNum% = 1
RecIdx% = 1
NamesFile% = FREEFILE
OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #NamesFile% LEN = LEN(Player)
DO WHILE AipNum% < 11
  GOSUB SkipInactiveAip
  TargetAip$ = "AIP" + LTRIM$(STR$(AipNum%))
  GET #NamesFile%, RecIdx%, Player
  IF INSTR(UCASE$(RTRIM$(Player.RealName)), UCASE$(RTRIM$(TargetAip$))) > 0 THEN
    BossBonus& = 600 * Player.GangMembers
    Player.Experience = Player.Experience + 5000
    Player.Money = Player.Money + BossBonus&
    GOSUB ClampStats
    IF Player.Level = 10 THEN
      Player.Experience = 100
      Player.Money = 1000
      Player.Bank = 0
      Player.Health = 100
      Player.Level = 1
      Player.GangMembers = 0
      Player.WeaponName = "Nothing"
      Player.WeaponNum = 0
      Player.Offense = 100
      Player.DefenseName = "Nothing"
      Player.DefenseNum = 0
      Player.Defense = 100
      Player.WeaponSell = 0
      Player.DefenseSell = 0
      Player.BossSeen = "N"
      Player.LastPlayed = DATE$
      Player.Dead = "N"
      Player.Health = 100
      Player.DaysInactive = 0
      Player.StoreRobs = 2
      Player.PunkFights = MaxPunkFights%
      Player.PlayerFights = MaxPlayerFights%
      Player.BossVisits = MaxBossVisits%
    END IF
    PUT #NamesFile%, RecIdx%, Player
    AipNum% = AipNum% + 1
  END IF
  RecIdx% = RecIdx% + 1
LOOP
CLOSE #NamesFile%

PRINT "     Recruiting Gang Members..."
AipNum% = 1
RecIdx% = 1
NamesFile% = FREEFILE
OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #NamesFile% LEN = LEN(Player)
DO WHILE AipNum% < 11
  GOSUB SkipInactiveAip
  TargetAip$ = "AIP" + LTRIM$(STR$(AipNum%))
  GET #NamesFile%, RecIdx%, Player
  IF INSTR(UCASE$(RTRIM$(Player.RealName)), UCASE$(RTRIM$(TargetAip$))) > 0 THEN
    IF Player.GangMembers < 10 THEN
      RecruitCnt% = 10 - Player.GangMembers
      DO UNTIL (1000 * RecruitCnt%) <= Player.Money OR RecruitCnt% = 0
        RecruitCnt% = RecruitCnt% - 1
      LOOP
      IF RecruitCnt% >= 1 THEN
        Player.Money = Player.Money - (1000 * RecruitCnt%)
        Player.GangMembers = Player.GangMembers + RecruitCnt%
        GOSUB ClampStats
      END IF
    END IF
    PUT #NamesFile%, RecIdx%, Player
    AipNum% = AipNum% + 1
  END IF
  RecIdx% = RecIdx% + 1
LOOP
CLOSE #NamesFile%

PRINT "     Knocking over Local Stores..."
AipNum% = 1
RecIdx% = 1
NamesFile% = FREEFILE
OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #NamesFile% LEN = LEN(Player)
DO WHILE AipNum% < 11
  GOSUB SkipInactiveAip
  TargetAip$ = "AIP" + LTRIM$(STR$(AipNum%))
  GET #NamesFile%, RecIdx%, Player
  IF INSTR(UCASE$(RTRIM$(Player.RealName)), UCASE$(RTRIM$(TargetAip$))) > 0 THEN
    RANDOMIZE TIMER
    RobExp% = INT(RND * 1500) + 1
    RANDOMIZE TIMER
    RobCash& = INT(RND * 700) + 1
    RobCash& = RobCash& * Player.Level
    Player.Experience = Player.Experience + RobExp%
    Player.Money = Player.Money + RobCash&
    GOSUB ClampStats
    PUT #NamesFile%, RecIdx%, Player
    AipNum% = AipNum% + 1
  END IF
  RecIdx% = RecIdx% + 1
LOOP
CLOSE #NamesFile%

PRINT "     Doing Punk Fights For The Day..."
AipNum% = 1
RecIdx% = 1
NamesFile% = FREEFILE
OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #NamesFile% LEN = LEN(Player)
DO WHILE AipNum% < 11
  GOSUB SkipInactiveAip
  TargetAip$ = "AIP" + LTRIM$(STR$(AipNum%))
  GET #NamesFile%, RecIdx%, Player
  IF INSTR(UCASE$(RTRIM$(Player.RealName)), UCASE$(RTRIM$(TargetAip$))) > 0 THEN
    DO WHILE Player.Health > 0 AND Player.Dead = "N" AND Player.PunkFights > 0
      RANDOMIZE TIMER
      FightRoll% = INT(RND * 100) + 1
      IF Player.Level = 1 THEN
        PunkReward% = INT(RND * 1000) + 1
        PunkOff% = INT(RND * 135) + 1
        PunkDef% = INT(RND * 135) + 1
        PunkHitChance% = 3
      ELSEIF Player.Level = 2 THEN
        PunkReward% = INT(RND * 1500) + 1
        PunkOff% = INT(RND * 280) + 1
        PunkDef% = INT(RND * 280) + 1
        PunkHitChance% = 4
      ELSEIF Player.Level = 3 THEN
        PunkReward% = INT(RND * 2000) + 1
        PunkOff% = INT(RND * 330) + 1
        PunkDef% = INT(RND * 330) + 1
        PunkHitChance% = 5
      ELSEIF Player.Level = 4 THEN
        PunkReward% = INT(RND * 2500) + 1
        PunkOff% = INT(RND * 590) + 1
        PunkDef% = INT(RND * 590) + 1
        PunkHitChance% = 6
      ELSEIF Player.Level = 5 THEN
        PunkReward% = INT(RND * 3000) + 1
        PunkOff% = INT(RND * 590) + 1
        PunkDef% = INT(RND * 590) + 1
        PunkHitChance% = 6
      ELSEIF Player.Level = 6 THEN
        PunkReward% = INT(RND * 3500) + 1
        PunkOff% = INT(RND * 940) + 1
        PunkDef% = INT(RND * 940) + 1
        PunkHitChance% = 7
      ELSEIF Player.Level = 7 THEN
        PunkReward% = INT(RND * 4000) + 1
        PunkOff% = INT(RND * 940) + 1
        PunkDef% = INT(RND * 940) + 1
        PunkHitChance% = 7
      ELSEIF Player.Level = 8 THEN
        PunkReward% = INT(RND * 4500) + 1
        PunkOff% = INT(RND * 1240) + 1
        PunkDef% = INT(RND * 1240) + 1
        PunkHitChance% = 8
      ELSEIF Player.Level = 9 THEN
        PunkReward% = INT(RND * 5000) + 1
        PunkOff% = INT(RND * 1240) + 1
        PunkDef% = INT(RND * 1240) + 1
        PunkHitChance% = 9
      ELSE
        PunkReward% = INT(RND * 5500) + 1
        PunkOff% = INT(RND * 1340) + 1
        PunkDef% = INT(RND * 1340) + 1
        PunkHitChance% = 10
      END IF

      IF PunkOff% > Player.Offense AND PunkDef% > Player.Defense THEN
        IF FightRoll% < 10 THEN
          DmgTaken% = 40
        ELSE
          DmgTaken% = INT(RND * 30) + 1
        END IF
        Player.Health = Player.Health - DmgTaken%
      END IF

      IF PunkOff% < Player.Offense AND PunkDef% < Player.Defense THEN
        DmgDealt% = INT(RND * 30) + 1
        PunkHealth% = PunkHealth% - DmgDealt%
      END IF

      IF PunkOff% >= Player.Offense AND PunkDef% <= Player.Defense THEN
        IF FightRoll% < 10 THEN
          DmgTaken% = INT(RND * 30) + 1
        ELSE
          DmgTaken% = INT(RND * 20) + 1
        END IF
        Player.Health = Player.Health - DmgTaken%
      END IF

      IF PunkOff% <= Player.Offense AND PunkDef% >= Player.Defense THEN
        DmgDealt% = INT(RND * 30) + 1
        PunkHealth% = PunkHealth% - DmgDealt%
      END IF

      IF Player.Offense > PunkOff% AND Player.Defense > PunkDef% AND FightRoll% >= PunkHitChance% THEN
        DmgDealt% = INT(RND * 40) + 1
        PunkHealth% = PunkHealth% - DmgDealt%
      END IF

      IF Player.Offense > PunkOff% AND Player.Defense > PunkDef% AND FightRoll% < PunkHitChance% THEN
        DmgTaken% = INT(RND * 100) + 1
        Player.Health = Player.Health - DmgTaken%
      END IF

      IF Player.Health >= 1 AND PunkHealth% <= 0 THEN
        Player.Health = 100
        Player.Money = Player.Money - 200
        IF Player.Money < 0 THEN
          Player.Money = 0
        END IF
      END IF

      IF Player.Health <= 0 THEN
        Player.Health = 0
        Player.Dead = "Y"
        EXIT DO
      END IF

      IF PunkHealth% <= 0 THEN
        Player.PunkFights = Player.PunkFights - 1
        Player.Money = PunkReward% + Player.Money
        GOSUB ClampStats
        RANDOMIZE TIMER
        Player.Experience = Player.Experience + INT(RND * 1000) + 1
        PunkHealth% = 100
      END IF
    LOOP
    PUT #NamesFile%, RecIdx%, Player
    AipNum% = AipNum% + 1
  END IF
  RecIdx% = RecIdx% + 1
LOOP
CLOSE #NamesFile%

PRINT "     Battling Other Gang Leaders..."
RANDOMIZE TIMER
AipNum% = INT(RND * 10) + 1
BattleCnt% = 1
RecIdx% = 1
NamesFile% = FREEFILE
OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #NamesFile% LEN = LEN(Player)
NumPlayers% = LOF(NamesFile%) / LEN(Player)
DO WHILE BattleCnt% < 3 AND RecIdx% <= NumPlayers%
  GOSUB SkipInactiveAip
  TargetAip$ = "AIP" + LTRIM$(STR$(AipNum%))
  GET #NamesFile%, RecIdx%, Player
  DidBattle$ = "N"
  IF INSTR(UCASE$(RTRIM$(Player.RealName)), UCASE$(RTRIM$(TargetAip$))) > 0 THEN
    IF Player.Dead = "N" THEN
      OppIdx% = RecIdx%
      AipOff% = Player.Offense
      AipDef% = Player.Defense
      DO UNTIL OppIdx% <> RecIdx% AND Player.Dead = "N"
        RANDOMIZE TIMER
        OppIdx% = INT(RND * NumPlayers%) + 1
        GET #NamesFile%, OppIdx%, Player
      LOOP

      IF (AipOff% + AipDef%) > (Player.Offense + Player.Defense) THEN
        StolenCash& = Player.Money * .2
        IF StolenCash& <= 0 THEN
          StolenCash& = 0
        END IF
        RANDOMIZE TIMER
        StolenGang% = INT(RND * Player.GangMembers) + 1
        IF StolenGang% > Player.GangMembers THEN
          StolenGang% = 0
        END IF
        IF StolenGang% <= 0 THEN
          StolenGang% = 0
        END IF
        IF StolenGang% > 4 THEN
          StolenGang% = 4
        END IF
        FmtNum$ = STR$(StolenCash&)
        GOSUB FormatNumber
        Player.Money = Player.Money - StolenCash&
        Player.GangMembers = Player.GangMembers - StolenGang%
        GOSUB ClampStats
        Player.Dead = "Y"
        OppAlias$ = RTRIM$(Player.GangAlias)

        CfgFile% = FREEFILE
        CHDIR "MAIL"
        OPEN "m" + LTRIM$(STR$(Player.MailNum)) + ".dat" FOR APPEND LOCK READ WRITE AS #CfgFile%
        CHDIR ".."
        PUT #NamesFile%, OppIdx%, Player
        GET #NamesFile%, RecIdx%, Player

        CHDIR "MAIL"
        PRINT #CfgFile%, "}" + RTRIM$(Player.GangAlias) + "}"
        PRINT #CfgFile%, Player.MailNum
        PRINT #CfgFile%, "}" + RTRIM$(Player.GangAlias) + "} has defeated you in battle!"
        PRINT #CfgFile%, RTRIM$(Player.GangAlias) + " stole $}" + LTRIM$(FmtNum$) + "} from you"
        PRINT #CfgFile%, "and recruited }" + LTRIM$(STR$(StolenGang%)) + "} of your }Gang Members}!"
        PRINT #CfgFile%, "                                                        "
        CLOSE #CfgFile%
        CHDIR ".."

        Player.Money = Player.Money + StolenCash&
        Player.GangMembers = Player.GangMembers + StolenGang%
        GOSUB ClampStats
        PUT #NamesFile%, RecIdx%, Player
      ELSE
        GET #NamesFile%, RecIdx%, Player
        StolenCash& = Player.Money * .2
        IF StolenCash& <= 0 THEN
          StolenCash& = 0
        END IF
        RANDOMIZE TIMER
        StolenGang% = INT(RND * Player.GangMembers) + 1
        IF StolenGang% > Player.GangMembers THEN
          StolenGang% = 0
        END IF
        IF StolenGang% <= 0 THEN
          StolenGang% = 0
        END IF
        IF StolenGang% > 4 THEN
          StolenGang% = 4
        END IF
        FmtNum$ = STR$(StolenCash&)
        GOSUB FormatNumber
        Player.Money = Player.Money - StolenCash&
        Player.GangMembers = Player.GangMembers - StolenGang%
        GOSUB ClampStats
        Player.Health = 0
        Player.Dead = "Y"
        OppAlias$ = RTRIM$(Player.GangAlias)
        AipMailNum% = Player.MailNum
        PUT #NamesFile%, RecIdx%, Player

        GET #NamesFile%, OppIdx%, Player
        CHDIR "MAIL"
        CfgFile% = FREEFILE
        OPEN "m" + LTRIM$(STR$(Player.MailNum)) + ".dat" FOR APPEND LOCK READ WRITE AS #CfgFile%
        PRINT #CfgFile%, "}" + RTRIM$(OppAlias$) + "}"
        PRINT #CfgFile%, AipMailNum%
        PRINT #CfgFile%, "You have killed }" + RTRIM$(OppAlias$) + "} in self defense!"
        PRINT #CfgFile%, "You stole $}" + LTRIM$(FmtNum$) + "} from " + RTRIM$(OppAlias$)
        PRINT #CfgFile%, "and also recruited }" + LTRIM$(STR$(StolenGang%)) + "} of " + RTRIM$(OppAlias$) + "'s }Gang Members}!"
        PRINT #CfgFile%, "                                                        "
        CLOSE #CfgFile%
        CHDIR ".."

        Player.Money = Player.Money + StolenCash&
        Player.GangMembers = Player.GangMembers + StolenGang%
        GOSUB ClampStats
        PUT #NamesFile%, OppIdx%, Player
      END IF
    END IF

    RANDOMIZE TIMER
    AipNum% = INT(RND * 10) + 1
    BattleCnt% = BattleCnt% + 1
    DidBattle$ = "Y"
  END IF

  IF DidBattle$ = "Y" THEN
    RecIdx% = 1
  ELSE
    RecIdx% = RecIdx% + 1
  END IF
LOOP
CLOSE #NamesFile%

PRINT ""
COLOR 9, 0
PRINT "AIP Daily Play Finished For " + DATE$
SLEEP 1
COLOR 7, 0
PRINT ""
END

' SkipInactiveAip: advances AipNum% past the 4 randomly skipped AIP indices.
SkipInactiveAip:
DO WHILE AipNum% = Skip1% OR AipNum% = Skip2% OR AipNum% = Skip3% OR AipNum% = Skip4%
  AipNum% = AipNum% + 1
LOOP
RETURN

' FormatNumber: inserts thousands commas into FmtNum$ (up to 9 digits).
FormatNumber:
IF LEN(RTRIM$(LTRIM$(FmtNum$))) < 9 THEN
  FmtNum$ = SPACE$(9 - LEN(FmtNum$)) + FmtNum$
ELSE
  FmtNum$ = LTRIM$(FmtNum$)
END IF
FmtNum$ = LEFT$(FmtNum$, 3) + "," + MID$(FmtNum$, 4, 3) + "," + RIGHT$(FmtNum$, 3)
IF INSTR(FmtNum$, " ,") > 0 THEN
  FmtNum$ = RIGHT$(FmtNum$, 7)
  FmtNum$ = SPACE$(11 - LEN(FmtNum$)) + FmtNum$
END IF
IF INSTR(FmtNum$, " ,") > 0 THEN
  FmtNum$ = RIGHT$(FmtNum$, 3)
  FmtNum$ = SPACE$(11 - LEN(FmtNum$)) + FmtNum$
END IF
RETURN

' ErrHandler: retries on file-locking errors (70/75), otherwise reports & exits.
ErrHandler:
IF ERR = 70 OR ERR = 75 THEN
  COLOR 15, 0
  PRINT "One moment please..."
  RESUME
ELSE
  PRINT ""
  COLOR 12, 0
  PRINT "An ERROR has occurred...Exiting GWAIP..."
  PRINT ""
  PRINT "Error #:"; STR$(ERR); "  ...  Line #:"; STR$(ERL)
  COLOR 7, 0
  PRINT ""
  END
END IF

' ClampStats: prevents negative Money or GangMembers values.
ClampStats:
IF Player.Money < 0 THEN Player.Money = 0
IF Player.GangMembers < 0 THEN Player.GangMembers = 0
RETURN
