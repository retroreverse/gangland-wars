' ============================================================================
' GANGLAND.BAS -- Gangland Wars v3.7 Main Door Executable
'
' Reconstructed from GANGLAND.EXE (220,014 bytes) in GANGL37.ZIP.
' Compiler: Microsoft QuickBASIC 4.50 (BC.EXE /O /V /E /C:512)
' Linker:   Microsoft LINK 3.69 (/EXEPACK /NOE /NOD)
' Libs:     BCOM45.LIB + DFRAME.LIB (DoorFrame v4.9)
'
' Numeric line numbers (100..5500) are preserved verbatim to match the
' original BC.EXE /E ERL line-number table (58 entries at 0xE40D..0xE4F5).
' ============================================================================

'$INCLUDE: 'DFRAME.INC'
  CLEAR , , 4096
Start: ProgName$ = "GANGLAND"
  Version$ = " v3.7"
  TimeOut% = 240
  Owner$ = "Jim Webb"
  Serial$ = "96525"
  CALL INITIALIZE
  ON ERROR GOTO ErrHandler
  CLOSE #1
  CALL CLRSCRN(0)
  CALL DETECT.ANSI
  IF Graphics% = 0 THEN
  Graphics% = -1
  END IF
  CALL RETRIES(50, 2)
  NewPlayerFlag$ = "N"
  AnsiFile$ = "open.ans"
  GOSUB ShowAnsi
TYPE KeyRec
  BbsName AS STRING * 35
  SysopName AS STRING * 30
  RegCode AS LONG
  Pad2    AS STRING * 25
END TYPE
DIM KeyData AS KeyRec
100 RegFlag$ = "N"
  IF EXISTS(("GANGLAND.KEY" + CHR$(0))) = 0 THEN
  OPEN (("NODE" + LTRIM$(STR$(NodeNum%))) + ".cfg") FOR INPUT AS #100
  LINE INPUT #100, CfgLine$
  LINE INPUT #100, CfgBbsName$
  LINE INPUT #100, CfgSysopFirst$
  LINE INPUT #100, CfgSysopLast$
  LINE INPUT #100, CfgLine$
  LINE INPUT #100, CfgLine$
  LINE INPUT #100, CfgLine$
  LINE INPUT #100, CfgLine$
  LINE INPUT #100, CfgGameTag$
  IF ((LEN(CfgGameTag$) < 1) OR (LEN(CfgGameTag$) > 5)) THEN CfgGameTag$ = "G"
  CLOSE #100
  OPEN "GANGLAND.KEY" FOR RANDOM AS #100 LEN = LEN(KeyData)
  GET #100, 1, KeyData
  RegKeySeed$ = ((RTRIM$(CfgBbsName$) + RTRIM$(CfgSysopFirst$)) + " ")
  IF CfgSysopLast$ = "" THEN RegKeySeed$ = RTRIM$(RegKeySeed$)
  RegKeySeed$ = ((RegKeySeed$ + RTRIM$(CfgSysopLast$)) + RTRIM$(ProgName$))
  FOR KeyIdx% = 1 TO LEN(RegKeySeed$)
  KeyChecksum& = (ASC(MID$(RegKeySeed$, KeyIdx%, 1)) + KeyChecksum&)
  NEXT
  KeyChecksum& = ((KeyChecksum& * KeyChecksum&) * 2)
  IF KeyData.RegCode = KeyChecksum& THEN RegFlag$ = "Y" ELSE RegFlag$ = "N"
  CLOSE #100
  END IF
  DispCodes% = 1
  DispRow% = 19
  DispCol% = 71
  DispText$ = (("%^" + UCASE$(CfgGameTag$)) + "^")
  GOSUB DisplayMsg
  DispFg% = 7
  DispCol% = 25
  DispCodes% = 1
  DispCenter% = 0
  DispBg% = 0
  IF RegFlag$ = "Y" THEN
  DispText$ = ((("REGISTERED TO: " + "{") + RTRIM$(KeyData.BbsName)) + "{")
  DispRow% = 21
  GOSUB DisplayMsg
  ELSE
  DispText$ = "REGISTERED TO: %^UNREGISTERED^"
  DispRow% = 21
  GOSUB DisplayMsg
  CALL DE.LAY(6)
  END IF
  GOSUB PressEnter
  CLOSE #1
TYPE PlayerRec
  RealName       AS STRING * 30
  GangAlias      AS STRING * 20
  MailNum        AS INTEGER
  BossVisits     AS INTEGER
  LastPlayed     AS STRING * 10
  Experience     AS LONG
  Bank           AS LONG
  PunkFights     AS INTEGER
  StoreRobs      AS INTEGER
  Health         AS INTEGER
  Money          AS LONG
  PlayerFights   AS INTEGER
  Level          AS INTEGER
  GangMembers    AS INTEGER
  WeaponName     AS STRING * 21
  WeaponNum      AS SINGLE
  WeaponSell     AS LONG
  Offense        AS INTEGER
  DefenseName    AS STRING * 18
  DefenseNum     AS SINGLE
  DefenseSell    AS LONG
  Defense        AS INTEGER
  Dead           AS STRING * 1
  BlackjackHands AS INTEGER
  BossSeen       AS STRING * 1
  InUse          AS STRING * 1
  DaysInactive   AS INTEGER
END TYPE
DIM Player AS PlayerRec
TYPE SortRecType
  GangAlias  AS STRING * 20
  Experience AS LONG
  Level      AS INTEGER
  Pad1       AS STRING * 1
  Dead       AS STRING * 1
END TYPE
DIM SortRec AS SortRecType
TYPE WeaponRec
  ItemName  AS STRING * 20
  BuyPrice  AS LONG
  SellPrice AS LONG
  Strength  AS INTEGER
END TYPE
DIM Weapon AS WeaponRec
TYPE ProtectRec
  ItemName  AS STRING * 20
  BuyPrice  AS LONG
  SellPrice AS LONG
  Strength  AS INTEGER
END TYPE
DIM Protect AS ProtectRec

' --- Load / Create Player Record (PLAYER.DAT) ---
200 LoadPlayerFile:
  FileNum% = FREEFILE
  OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #FileNum% LEN = LEN(Player)
  RecIdx% = 1
  NumPlayers% = (LOF(FileNum%) \ 154)
  FoundFlag$ = "N"
  FOR RecIdx% = 1 TO NumPlayers%
  GET #FileNum%, RecIdx%, Player
  IF INSTR(UCASE$(RTRIM$(Player.RealName)), UCASE$(RTRIM$(Name$))) > 0 THEN
  IF Player.LastPlayed <> DATE$ THEN
  Player.BossSeen = "N"
  Player.Dead = "N"
  Player.LastPlayed = DATE$
  Player.Dead = "N"
  Player.Health = 100
  Player.DaysInactive = 0
  Player.StoreRobs = 2
  IF RegFlag$ = "Y" THEN
  TempFile% = FREEFILE
  OPEN (("node" + LTRIM$(STR$(NodeNum%))) + ".cfg") FOR INPUT SHARED AS #TempFile%
  INPUT #TempFile%, CfgLine$, CfgLine$, CfgLine$, CfgLine$, CfgPunkFights%, CfgPlayerFights%, CfgBossVisits%, CfgBlackjack%, CfgGameTag$
  CLOSE #TempFile%
  Player.PunkFights = CfgPunkFights%
  Player.PlayerFights = CfgPlayerFights%
  Player.BossVisits = CfgBossVisits%
  Player.BlackjackHands = CfgBlackjack%
  ELSE
  Player.PunkFights = 20
  Player.PlayerFights = 3
  Player.BossVisits = 3
  Player.BlackjackHands = 3
  END IF
  END IF
  Player.InUse = "Y"
  FoundFlag$ = "Y"
  PlayerRecNum% = RecIdx%
  EXIT FOR
  END IF
  NEXT
300 CLOSE #FileNum%
  IF FoundFlag$ = "N" THEN
  AnsiFile$ = "screen.ans"
  GOSUB ShowAnsi
  DispText$ = "Welcome to Gangland Wars!"
  DispFg% = 7
  DispRow% = 4
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  DispText$ = ("~You're not a player here~ " + Name$)
  DispFg% = 15
  DispRow% = 6
  GOSUB DisplayMsg
  DispText$ = "Would you like to play? [}Y}/}N}]"
  DispFg% = 7
  DispRow% = 8
  GOSUB DisplayMsg
  Response$ = ""
  DO UNTIL ((UCASE$(Response$) = "Y") OR (UCASE$(Response$) = "N"))
  InputRow% = 8
  InputCol% = 39
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "N" THEN
  GOTO QuitDoor
  END IF

' --- New Player Registration & Gang Alias Selection ---
400 PromptNewAlias:
  CALL IN.PUT(20, 0, 9, 0, 0, "Which Alias would you like to use? ", 7, 0, 10, 9, 1)
  ChosenAlias$ = Response$
  IF UCASE$(Response$) = "" THEN
  GOTO QuitDoor
  END IF
  CALL NAMECASE(ChosenAlias$)
  GOSUB OpenPlayerFile
  RecIdx% = 1
  NumPlayers% = (LOF(FileNum%) \ 154)
  FOR RecIdx% = 1 TO NumPlayers%
  GET #FileNum%, RecIdx%, Player
  IF UCASE$(RTRIM$(Player.GangAlias)) = UCASE$(ChosenAlias$) THEN
  CLOSE #FileNum%
  DispText$ = "Sorry...That Alias is already in use here!"
  DispFg% = 3
  DispRow% = 16
  DispCenter% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  CALL CLRMOL(10, 9, 65, 0)
  CALL CLRMOL(11, 9, 65, 0)
  CALL CLRMOL(16, 9, 65, 0)
  GOTO PromptNewAlias
  END IF
  NEXT
  CLOSE #FileNum%
  DispText$ = (ChosenAlias$ + " ~is the Alias you want to use? [~Y/N~]~")
  DispFg% = 11
  DispRow% = 11
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsgNoLF
  Response$ = ""
  DO UNTIL ((UCASE$(Response$) = "Y") OR (UCASE$(Response$) = "N"))
  InputRow% = 11
  InputCol% = 0
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "Y" THEN
  Player.GangAlias = ChosenAlias$
  ELSE
  CALL CLRMOL(10, 9, 65, 0)
  CALL CLRMOL(11, 9, 65, 0)
  GOTO PromptNewAlias
  END IF
  DispText$ = "Hang on and we'll set up your player!  Good Luck!"
  DispFg% = 11
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 0
  GOSUB DisplayMsg
  CALL DE.LAY(2)
  PageIdx% = 1
  DO WHILE PageIdx% < 6
  AnsiFile$ = (("instruc" + LTRIM$(STR$(PageIdx%))) + ".ans")
  GOSUB ShowAnsi
  GOSUB PressEnter
  PageIdx% = PageIdx% + 1
  LOOP
  GOTO InitNewPlayer
  END IF
  IF ((Player.Dead = "Y") AND (Player.LastPlayed = DATE$)) THEN
  CALL CLRSCRN(0)
  DispText$ = "}Sorry...}You have been killed today!  Try again tomorrow!"
  DispFg% = 9
  DispRow% = 12
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO QuitDoor
  END IF
500
  GOSUB OpenPlayerFile
  PUT #FileNum%, PlayerRecNum%, Player
  RecIdx% = 1
  NumPlayers% = (LOF(FileNum%) \ 154)
  FOR RecIdx% = 1 TO NumPlayers%
  GET #FileNum%, RecIdx%, Player
  GOSUB ClampStats
  Player.InUse = "N"
  PUT #FileNum%, RecIdx%, Player
  NEXT
  GET #FileNum%, PlayerRecNum%, Player
  Player.InUse = "Y"
  PUT #FileNum%, PlayerRecNum%, Player
  CLOSE #FileNum%

' --- Main Street Menu & Unread Mail Check ---
600 MainMenu:
  CHDIR "MAIL"
  IF EXISTS(((("m" + LTRIM$(STR$(Player.MailNum))) + ".dat") + CHR$(0))) = 0 THEN
  FileNum% = FREEFILE
  OPEN (("m" + LTRIM$(STR$(Player.MailNum))) + ".dat") FOR INPUT LOCK READ WRITE AS #FileNum%
  TempFile% = FREEFILE
  OPEN (("mt" + LTRIM$(STR$(Player.MailNum))) + ".dat") FOR OUTPUT LOCK READ WRITE AS #TempFile%
  DO WHILE NOT EOF(FileNum%)
  LINE INPUT #FileNum%, DispText$
  PRINT #TempFile%, DispText$
  LOOP
  CLOSE #FileNum%
  KILL (("m" + LTRIM$(STR$(Player.MailNum))) + ".dat")
  CLOSE #TempFile%
  FileNum% = FREEFILE
  OPEN (("mt" + LTRIM$(STR$(Player.MailNum))) + ".dat") FOR INPUT LOCK READ WRITE AS #FileNum%
  DO WHILE NOT EOF(FileNum%)
  CHDIR ".."
  AnsiFile$ = "message.ans"
  GOSUB ShowAnsi
  CHDIR "MAIL"
  LINE INPUT #FileNum%, MailLine$
  DispText$ = RTRIM$(MailLine$)
  DispCenter% = 0
  DispCodes% = 1
  DispRow% = 6
  DispCol% = 36
  DispFg% = 9
  GOSUB DisplayMsg
  INPUT #FileNum%, SenderMailNum%
  LINE INPUT #FileNum%, DispText$
  DispCenter% = 0
  DispCol% = 8
  DispRow% = 8
  GOSUB DisplayMsg
  LINE INPUT #FileNum%, DispText$
  DispRow% = 9
  GOSUB DisplayMsg
  LINE INPUT #FileNum%, DispText$
  DispRow% = 10
  GOSUB DisplayMsg
  LINE INPUT #FileNum%, DispText$
  DispRow% = 11
  GOSUB DisplayMsg
  Response$ = "Z"
  InputRow% = 13
  InputCol% = 38
  DO UNTIL (((UCASE$(Response$) = "Y") OR (UCASE$(Response$) = "N")) OR (Response$ = ""))
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "N" THEN
  ELSE
  CHDIR ".."
  AnsiFile$ = "reply.ans"
  GOSUB ShowAnsi
  CHDIR "MAIL"
  MailMsg1$ = ""
  MailMsg2$ = ""
  MailMsg3$ = ""
  MailMsg4$ = ""
  MailDone$ = "N"
  DO WHILE MailDone$ <> "Y"
  CALL IN.PUT(65, 0, 15, 1, 0, "", 0, 0, 10, 8, 1)
  MailMsg1$ = Response$
  IF RTRIM$(MailMsg1$) = "" THEN
  MailDone$ = "Y"
  EXIT DO
  END IF
  CALL IN.PUT(65, 0, 15, 1, 0, "", 0, 0, 12, 8, 1)
  MailMsg2$ = Response$
  IF RTRIM$(MailMsg2$) = "" THEN
  MailDone$ = "Y"
  EXIT DO
  END IF
  CALL IN.PUT(65, 0, 15, 1, 0, "", 0, 0, 14, 8, 1)
  MailMsg3$ = Response$
  IF RTRIM$(MailMsg3$) = "" THEN
  MailDone$ = "Y"
  EXIT DO
  END IF
  CALL IN.PUT(65, 0, 15, 1, 0, "", 0, 0, 16, 8, 1)
  MailMsg4$ = Response$
  MailDone$ = "Y"
  EXIT DO
  LOOP
  IF RTRIM$(MailMsg1$) = "" THEN
  ELSE
  IF RTRIM$(MailMsg2$) = "" THEN
  MailMsg2$ = "                                                     "
  END IF
  IF RTRIM$(MailMsg3$) = "" THEN
  MailMsg3$ = "                                                     "
  END IF
  IF RTRIM$(MailMsg4$) = "" THEN
  MailMsg4$ = "                                                     "
  END IF
  TempFile% = FREEFILE
  OPEN (("m" + LTRIM$(STR$(SenderMailNum%))) + ".dat") FOR APPEND LOCK READ WRITE AS #TempFile%
  PRINT #TempFile%, RTRIM$(Player.GangAlias)
  PRINT #TempFile%, Player.MailNum
  PRINT #TempFile%, MailMsg1$
  PRINT #TempFile%, MailMsg2$
  PRINT #TempFile%, MailMsg3$
  PRINT #TempFile%, MailMsg4$
  CLOSE #TempFile%
  DispText$ = "}Mail} Sent!"
  DispRow% = 9
  DispCol% = 8
  DispCenter% = 0
  DispFg% = 9
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  END IF
  END IF
  LOOP
  CLOSE #FileNum%
  KILL (("mt" + LTRIM$(STR$(Player.MailNum))) + ".dat")
  END IF
  CHDIR ".."
  AnsiFile$ = "main.ans"
  GOSUB ShowAnsi
  DispText$ = "*}E}}nter}-*}C}}hoice:}-}[ ]}"
  DispFg% = 8
  DispRow% = 19
  DispCol% = 32
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
700 MainMenuPrompt:
  InputRow% = 19
  InputCol% = 47
  GOSUB GetOneKey
  IF UCASE$(Response$) = "R" THEN
  GOTO RecruitMenu
  ELSEIF UCASE$(Response$) = "P" THEN
  GOTO BankMenu
  ELSEIF UCASE$(Response$) = "F" THEN
  GOTO FindPunkFight
  ELSEIF UCASE$(Response$) = "V" THEN
  GOTO VisitTheBoss
  ELSEIF UCASE$(Response$) = "L" THEN
  GOTO ListPlayers
  ELSEIF UCASE$(Response$) = "H" THEN
  GOTO GhettoHospital
  ELSEIF UCASE$(Response$) = "K" THEN
  GOTO AttackPlayerMenu
  ELSEIF UCASE$(Response$) = "T" THEN
  GOTO TrainMaster
  ELSEIF UCASE$(Response$) = "C" THEN
  GOTO ShowStats
  ELSEIF UCASE$(Response$) = "W" THEN
  GOTO WeaponShop
  ELSEIF UCASE$(Response$) = "D" THEN
  GOTO ProtectShop
  ELSEIF UCASE$(Response$) = "I" THEN
  GOTO ShowInstructions
  ELSEIF UCASE$(Response$) = "G" THEN
  GOTO TheBarMenu
  ELSEIF UCASE$(Response$) = "S" THEN
  GOTO SendMailMenu
  ELSEIF UCASE$(Response$) = "B" THEN
  GOTO RobStore
  ELSEIF UCASE$(Response$) = "Q" THEN
  GOTO SaveAndExit
  ELSE
  GOTO MainMenuPrompt
  END IF

' --- Convenience Store Robbery ---
RobStore:
  IF Player.StoreRobs = 0 THEN
  CALL CLRSCRN(0)
  DispFg% = 9
  DispCenter% = 1
  DispRow% = 12
  DispCodes% = 1
  DispText$ = "You are very }tired} you can battle more Leaders }tomorrow}!"
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO MainMenu
  END IF
  AnsiFile$ = "fightgl.ans"
  GOSUB ShowAnsi
  InputRow% = 5
  InputCol% = 44
  InputFg% = 15
  InputMaxLen% = 20
  GOSUB GetLineInput
  IF RTRIM$(Response$) = "" THEN
  GOTO MainMenu
  END IF
  SearchName$ = RTRIM$(Response$)
  GOSUB OpenPlayerFile
  PUT #FileNum%, PlayerRecNum%, Player
  SelfAlias$ = Player.GangAlias
  SelfMailNum% = Player.MailNum
  TempFile% = FREEFILE
  OPEN (("plt" + LTRIM$(STR$(NodeNum%))) + ".dat") FOR OUTPUT AS #TempFile%
  CLOSE #TempFile%
  OPEN (("plt" + LTRIM$(STR$(NodeNum%))) + ".dat") FOR RANDOM LOCK READ WRITE AS #TempFile% LEN = LEN(Player)
800 RecIdx% = 1
  NumPlayers% = (LOF(FileNum%) \ 154)
  FOR RecIdx% = 1 TO NumPlayers%
  GET #FileNum%, RecIdx%, Player
  PUT #TempFile%, RecIdx%, Player
  NEXT
  CLOSE #FileNum%
  RecIdx% = 1
  TargetFound$ = "N"
  SelfMatch$ = "N"
  FOR RecIdx% = 1 TO NumPlayers%
  GET #TempFile%, RecIdx%, Player
  IF INSTR(UCASE$(RTRIM$(Player.GangAlias)), UCASE$(RTRIM$(SearchName$))) > 0 THEN
  IF ((RTRIM$(UCASE$(Player.GangAlias)) = RTRIM$(UCASE$(SelfAlias$))) OR (RTRIM$(UCASE$(Player.GangAlias)) = "DELETED")) THEN
  ELSE
  CALL CLRMOL(7, 7, 66, 0)
  DispRow% = 7
  DispFg% = 9
  DispCenter% = 1
  DispCodes% = 1
  DispText$ = (("Do battle with }" + RTRIM$(Player.GangAlias)) + "}? (}Y}/}n})")
  GOSUB DisplayMsgNoLF
  InputRow% = 7
  InputCol% = 0
  SelfMatch$ = "Y"
  Response$ = "Z"
  DO UNTIL (((UCASE$(Response$) = "Y") OR (UCASE$(Response$) = "N")) OR (Response$ = ""))
  GOSUB GetOneKey
  LOOP
  HasMailFlag$ = "Y"
  IF UCASE$(Response$) = "N" THEN GOTO NextAttackTarget
  IF Player.InUse = "Y" THEN
  CALL CLRMOL(7, 7, 66, 0)
  DispText$ = (("}" + RTRIM$(Player.GangAlias)) + "} is off battling...Try }again} later!")
  GOSUB DisplayMsg
  GOSUB PressEnter
  HasMailFlag$ = "N"
  END IF
  IF HasMailFlag$ = "Y" THEN
  IF Player.Dead = "Y" THEN
  CALL CLRMOL(7, 7, 66, 0)
  DispText$ = (("}" + RTRIM$(Player.GangAlias)) + "} is already ^dead^!")
  GOSUB DisplayMsg
  GOSUB PressEnter
  ELSE
  TargetFound$ = "Y"
  EnemyHealth% = Player.Health
  EnemyMailNum% = Player.MailNum
  EnemyAlias$ = Player.GangAlias
  EnemyGang% = Player.GangMembers
  EnemyMoney& = Player.Money
  EnemyPower% = (Player.Offense + Player.Defense)
  EXIT FOR
  END IF
  END IF
NextAttackTarget: END IF
  END IF
  NEXT
  CLOSE #TempFile%
  IF TargetFound$ = "N" THEN
  DispRow% = 7
  DispCenter% = 1
  DispCodes% = 1
  DispFg% = 9
  CALL CLRMOL(7, 7, 66, 0)
  IF SelfMatch$ = "Y" THEN
  DispText$ = "No one else }found} by that name!"
  ELSE
  DispText$ = "No one }found} by that name!"
  END IF
  GOSUB DisplayMsg
  GOSUB PressEnter
  KILL (("plt" + LTRIM$(STR$(NodeNum%))) + ".dat")
  GOSUB OpenPlayerFile
  GET #FileNum%, PlayerRecNum%, Player
  CLOSE #FileNum%
  GOTO MainMenu
  ELSE
  GOSUB OpenPlayerFile
  GET #FileNum%, PlayerRecNum%, Player
  CLOSE #FileNum%
900
  CALL CLRMOL(5, 7, 66, 0)
  CALL CLRMOL(7, 7, 66, 0)
  DispCenter% = 0
  DispFg% = 15
  DispRow% = 5
  DispCol% = 8
  DispText$ = (((RTRIM$(Player.GangAlias) + "'s *}H}ealth: @") + LTRIM$(STR$(Player.Health))) + "%@")
  DispCodes% = 1
  GOSUB DisplayMsg
  DispRow% = 6
  DispCol% = 8
  DispText$ = (((RTRIM$(EnemyAlias$) + "'s *}H}ealth: @") + LTRIM$(STR$(EnemyHealth%))) + "%@")
  GOSUB DisplayMsg
  DispText$ = ("~You encounter~ " + RTRIM$(EnemyAlias$))
  DispRow% = 8
  DispCol% = 9
  GOSUB DisplayMsg
  DispFg% = 9
  DispRow% = 12
  DispText$ = "[}F}]ight / [}C}]hicken Out"
  GOSUB DisplayMsg
  Response$ = ""
  DO UNTIL ((UCASE$(Response$) = "F") OR (UCASE$(Response$) = "C"))
  InputRow% = 12
  InputCol% = 32
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "C" THEN
  GOTO MainMenu
  END IF
  Player.StoreRobs = Player.StoreRobs - 1
  CALL CLRMOL(12, 7, 66, 0)
  CALL CLRMOL(8, 7, 66, 0)
1000
  DO UNTIL ((Player.Health <= 0) OR (EnemyHealth% <= 0))
  CALL CLEARBUFFER(0)
  CALL CLRMOL(10, 7, 66, 0)
  DispRow% = 10
  DispCol% = 9
  DispCodes% = 1
  DispFg% = 12
  PlayerPower% = (Player.Offense + Player.Defense)
  RANDOMIZE TIMER
  EnemyDamage% = INT(RND * 80) + 1
  IF PlayerPower% <= EnemyPower% THEN
  DispText$ = (((RTRIM$(EnemyAlias$) + " }hits you for a} ") + LTRIM$(STR$(EnemyDamage%))) + " }health decrease!}")
  Player.Health = Player.Health - EnemyDamage%
  END IF
  IF PlayerPower% > EnemyPower% THEN
  DispFg% = 11
  DispText$ = (((("}You hit} " + RTRIM$(EnemyAlias$)) + " }for a} ") + LTRIM$(STR$(EnemyDamage%))) + " }health decrease!}")
  EnemyHealth% = EnemyHealth% - EnemyDamage%
  END IF
  GOSUB DisplayMsg
  CALL CLRMOL(5, 7, 66, 0)
  IF Player.Health < 0 THEN
  Player.Health = 0
  DispCenter% = 0
  DispFg% = 15
  DispRow% = 5
  DispCol% = 8
  DispText$ = (((RTRIM$(Player.GangAlias) + "'s *}H}ealth: @") + LTRIM$(STR$(Player.Health))) + "%@")
  GOSUB DisplayMsg
  EXIT DO
  END IF
  DispText$ = (((RTRIM$(Player.GangAlias) + "'s *}H}ealth: @") + LTRIM$(STR$(Player.Health))) + "%@")
  DispRow% = 5
  DispCol% = 8
  DispFg% = 15
  GOSUB DisplayMsg
  CALL CLRMOL(6, 7, 66, 0)
  IF EnemyHealth% < 0 THEN
  EnemyHealth% = 0
  DispCodes% = 1
  DispRow% = 6
  DispCol% = 8
  DispFg% = 15
  DispText$ = (((RTRIM$(EnemyAlias$) + "'s *}H}ealth: @") + LTRIM$(STR$(EnemyHealth%))) + "%@")
  GOSUB DisplayMsg
  EXIT DO
  END IF
  DispText$ = (((RTRIM$(EnemyAlias$) + "'s *}H}ealth: @") + LTRIM$(STR$(EnemyHealth%))) + "%@")
  DispRow% = 6
  DispCol% = 8
  DispFg% = 15
  GOSUB DisplayMsg
  DispFg% = 9
  DispRow% = 16
  DispCenter% = 1
  DispCodes% = 1
  DispText$ = "[}A}]ttack  /  [}R}]un For your Life"
  GOSUB DisplayMsg
  DispCenter% = 0
  Response$ = ""
  DO UNTIL ((UCASE$(Response$) = "R") OR (UCASE$(Response$) = "A"))
  InputRow% = 16
  InputCol% = 56
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "R" THEN
  KILL (("plt" + LTRIM$(STR$(NodeNum%))) + ".dat")
  GOTO MainMenu
  END IF
  LOOP
1100
  CALL CLRMOL(16, 7, 66, 0)
  IF Player.Health <= 0 THEN
  DispFg% = 12
  DispRow% = 12
  DispCol% = 9
  DispText$ = (("You have been killed by @" + RTRIM$(EnemyAlias$)) + "@")
  GOSUB DisplayMsg
  IF Player.Money = 0 THEN
  LootMoney& = 0
  ELSE
  LootMoney& = Player.Money * .2
  IF LootMoney& < 0 THEN
  LootMoney& = 0
  END IF
  END IF
  IF Player.GangMembers = 0 THEN
  GangLost% = 0
  ELSE
  RANDOMIZE TIMER
  GangLost% = INT(RND * Player.GangMembers) + 1
  IF GangLost% > Player.GangMembers THEN
  GangLost% = 0
  END IF
  IF GangLost% < 0 THEN
  GangLost% = 0
  END IF
  IF GangLost% > 4 THEN
  GangLost% = 4
  END IF
  END IF
  FmtBuf$ = STR$(LootMoney&)
  GOSUB FormatNumber
  DispRow% = 13
  DispFg% = 15
  DispText$ = (((RTRIM$(EnemyAlias$) + " ~takes $~") + LTRIM$(FmtBuf$)) + "~ from you...~")
  GOSUB DisplayMsg
  DispRow% = 14
  IF GangLost% = 0 THEN
  DispText$ = "~Good thing you~ didn't ~have any~ Gang Members ~to lose!~"
  ELSE
  DispText$ = (((LTRIM$(STR$(GangLost%)) + " ~of your Gang Members also join~ ") + RTRIM$(EnemyAlias$)) + "'s ~Gang!~")
  END IF
  GOSUB DisplayMsg
  CALL CLEARBUFFER(0)
  Player.GangMembers = Player.GangMembers - GangLost%
  Player.Money = (Player.Money - LootMoney&)
  GOSUB ClampStats
  GOSUB OpenPlayerFile
  PUT #FileNum%, PlayerRecNum%, Player
  GET #FileNum%, EnemyMailNum%, Player
  Player.GangMembers = Player.GangMembers + GangLost%
  Player.Money = (Player.Money + LootMoney&)
  GOSUB ClampStats
  Player.Experience = Player.Experience + INT(RND * 2000) + 1
  PUT #FileNum%, EnemyMailNum%, Player
  GET #FileNum%, PlayerRecNum%, Player
  CLOSE #FileNum%
  CHDIR "MAIL"
  FileNum% = FREEFILE
1200 OPEN (("m" + LTRIM$(STR$(EnemyMailNum%))) + ".dat") FOR APPEND LOCK READ WRITE AS #FileNum%
  PRINT #FileNum%, (("}" + RTRIM$(Player.GangAlias)) + "}")
  PRINT #FileNum%, Player.MailNum
  PRINT #FileNum%, (("You have killed }" + RTRIM$(Player.GangAlias)) + "} in self defense!")
  PRINT #FileNum%, (((("You stole $}" + LTRIM$(FmtBuf$)) + "} from ") + RTRIM$(Player.GangAlias)) + "...")
  IF GangLost% = 0 THEN
  PRINT #FileNum%, (("too bad }" + RTRIM$(Player.GangAlias)) + "} didn't have any Gang Members to take!")
  ELSE
  PRINT #FileNum%, (((("and also recruited }" + LTRIM$(STR$(GangLost%))) + "} of ") + RTRIM$(Player.GangAlias)) + "'s }Gang Members}!")
  END IF
  PRINT #FileNum%, "                                                        "
  CLOSE #FileNum%
  CHDIR ".."
  Player.Dead = "Y"
  Player.Health = 0
  GOSUB PressEnter
  KILL (("plt" + LTRIM$(STR$(NodeNum%))) + ".dat")
  GOTO SaveAndExit
  END IF
  IF EnemyHealth% <= 0 THEN
  DispFg% = 11
  DispRow% = 12
  DispCol% = 9
  DispText$ = ("^You have killed^ " + RTRIM$(EnemyAlias$))
  GOSUB DisplayMsg
  IF EnemyMoney& = 0 THEN
  LootMoney& = 0
  ELSE
  LootMoney& = EnemyMoney& * .2
  IF LootMoney& < 0 THEN
  LootMoney& = 0
  END IF
  END IF
  IF EnemyGang% = 0 THEN
  GangLost% = 0
  ELSE
  RANDOMIZE TIMER
  GangLost% = INT(RND * EnemyGang%) + 1
  IF GangLost% > EnemyGang% THEN
  GangLost% = 0
  END IF
  IF GangLost% < 0 THEN
  GangLost% = 0
  END IF
  IF GangLost% > 4 THEN
  GangLost% = 4
  END IF
  END IF
  FmtBuf$ = STR$(LootMoney&)
  GOSUB FormatNumber
  DispFg% = 15
  DispRow% = 13
  IF LootMoney& = 0 THEN
  DispText$ = "~You search the dead body but don't find any~ money~!~"
  ELSE
  DispText$ = ("~You search the dead body and find $~" + LTRIM$(FmtBuf$))
  END IF
  GOSUB DisplayMsg
  IF GangLost% = 0 THEN
  DispText$ = (("~Too bad~ " + RTRIM$(EnemyAlias$)) + " ~didn't have any Gang Members to steal!~")
  ELSE
  DispText$ = ((("~You steal~ " + LTRIM$(STR$(GangLost%))) + " ~Gang Member(s) from~ ") + RTRIM$(EnemyAlias$))
  END IF
  DispRow% = 14
  GOSUB DisplayMsg
  Player.Money = (Player.Money + LootMoney&)
  Player.GangMembers = Player.GangMembers + GangLost%
  GOSUB ClampStats
  RANDOMIZE TIMER
  Player.Experience = Player.Experience + INT(RND * 2000) + 1
  GOSUB OpenPlayerFile
  PUT #FileNum%, PlayerRecNum%, Player
  GET #FileNum%, EnemyMailNum%, Player
  Player.Money = (Player.Money - LootMoney&)
  Player.GangMembers = Player.GangMembers - GangLost%
  GOSUB ClampStats
  Player.Dead = "Y"
  PUT #FileNum%, EnemyMailNum%, Player
  GET #FileNum%, PlayerRecNum%, Player
  CLOSE #FileNum%
  CHDIR "MAIL"
  FileNum% = FREEFILE
  OPEN (("m" + LTRIM$(STR$(EnemyMailNum%))) + ".dat") FOR APPEND LOCK READ WRITE AS #FileNum%
  PRINT #FileNum%, (("}" + RTRIM$(Player.GangAlias)) + "}")
  PRINT #FileNum%, Player.MailNum
  PRINT #FileNum%, (("}" + RTRIM$(Player.GangAlias)) + "} has defeated you in battle!")
  PRINT #FileNum%, (((RTRIM$(Player.GangAlias) + " stole $}") + LTRIM$(FmtBuf$)) + "} from you...")
  IF GangLost% = 0 THEN
  PRINT #FileNum%, (("although }" + RTRIM$(Player.GangAlias)) + "} didn't take any Gang Members!")
  ELSE
  PRINT #FileNum%, (("and recruited }" + LTRIM$(STR$(GangLost%))) + "} of your }Gang Members}!")
  END IF
  PRINT #FileNum%, "                                                        "
  CLOSE #FileNum%
  CHDIR ".."
  GOSUB PressEnter
  KILL (("plt" + LTRIM$(STR$(NodeNum%))) + ".dat")
  GOTO MainMenu
  END IF
  END IF

' --- Send Inter-Player Mail ---
1300 SendMailMenu:
  AnsiFile$ = "mail.ans"
  GOSUB ShowAnsi
  InputFg% = 15
  InputMaxLen% = 20
  InputRow% = 6
  InputCol% = 42
  GOSUB GetLineInput
  IF RTRIM$(Response$) = "" THEN
  GOTO MainMenu
  END IF
  SearchName$ = RTRIM$(Response$)
  TempFile% = FREEFILE
  OPEN (("mailt" + LTRIM$(STR$(NodeNum%))) + ".dat") FOR OUTPUT LOCK READ WRITE AS #TempFile%
  CLOSE #TempFile%
  GOSUB OpenPlayerFile
  PUT #FileNum%, PlayerRecNum%, Player
  SelfAlias$ = Player.GangAlias
  SelfMailNum% = Player.MailNum
  RecIdx% = 1
  NumPlayers% = (LOF(FileNum%) \ 154)
  TempFile% = FREEFILE
  OPEN (("mailt" + LTRIM$(STR$(NodeNum%))) + ".dat") FOR RANDOM LOCK READ WRITE AS #TempFile% LEN = LEN(Player)
  FOR RecIdx% = 1 TO NumPlayers%
  GET #FileNum%, RecIdx%, Player
  PUT #TempFile%, RecIdx%, Player
  NEXT
  CLOSE #FileNum%
  TargetFound$ = "N"
  SelfMatch$ = "N"
  RecIdx% = 1
  NumPlayers% = (LOF(TempFile%) \ 154)
  FOR RecIdx% = 1 TO NumPlayers%
  GET #TempFile%, RecIdx%, Player
  IF INSTR(UCASE$(RTRIM$(Player.GangAlias)), UCASE$(RTRIM$(SearchName$))) > 0 THEN
  IF ((RTRIM$(UCASE$(Player.GangAlias)) = RTRIM$(UCASE$(SelfAlias$))) OR (RTRIM$(UCASE$(Player.GangAlias)) = "DELETED")) THEN
  ELSE
  CALL CLRMOL(8, 7, 66, 0)
  DispRow% = 8
  DispFg% = 9
  DispCenter% = 1
  DispCodes% = 1
  DispText$ = (("Send Mail to }" + RTRIM$(Player.GangAlias)) + "}? (}Y}/}n})")
  GOSUB DisplayMsgNoLF
  InputRow% = 8
  InputCol% = 0
  SelfMatch$ = "Y"
  Response$ = "Z"
  DO UNTIL (((UCASE$(Response$) = "Y") OR (UCASE$(Response$) = "N")) OR (Response$ = ""))
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "N" THEN GOTO NextMailTarget
  TargetFound$ = "Y"
  EXIT FOR
NextMailTarget: END IF
  END IF
  NEXT
  CLOSE #TempFile%
  IF TargetFound$ = "N" THEN
  DispRow% = 8
  DispCenter% = 1
  DispCodes% = 1
  DispFg% = 9
  CALL CLRMOL(8, 7, 64, 0)
  IF SelfMatch$ = "Y" THEN
  DispText$ = "No one else }found} by that name!"
  ELSE
  DispText$ = "No one }found} by that name!"
  END IF
  GOSUB DisplayMsg
  GOSUB PressEnter
  ELSE
  MailMsg1$ = ""
  MailMsg2$ = ""
  MailMsg3$ = ""
  MailMsg4$ = ""
  MailDone$ = "N"
  DO WHILE MailDone$ <> "Y"
  CALL IN.PUT(65, 0, 15, 1, 0, "", 0, 0, 10, 8, 1)
  MailMsg1$ = Response$
  IF RTRIM$(MailMsg1$) = "" THEN
  MailDone$ = "Y"
  EXIT DO
  END IF
  CALL IN.PUT(65, 0, 15, 1, 0, "", 0, 0, 12, 8, 1)
  MailMsg2$ = Response$
  IF RTRIM$(MailMsg2$) = "" THEN
  MailDone$ = "Y"
  EXIT DO
  END IF
  CALL IN.PUT(65, 0, 15, 1, 0, "", 0, 0, 14, 8, 1)
  MailMsg3$ = Response$
  IF RTRIM$(MailMsg3$) = "" THEN
  MailDone$ = "Y"
  EXIT DO
  END IF
  CALL IN.PUT(65, 0, 15, 1, 0, "", 0, 0, 16, 8, 1)
  MailMsg4$ = Response$
  MailDone$ = "Y"
  EXIT DO
  LOOP
  IF RTRIM$(MailMsg1$) = "" THEN GOTO EndSendMail
  IF RTRIM$(MailMsg2$) = "" THEN
  MailMsg2$ = "                                                     "
  END IF
  IF RTRIM$(MailMsg3$) = "" THEN
  MailMsg3$ = "                                                     "
  END IF
  IF RTRIM$(MailMsg4$) = "" THEN
  MailMsg4$ = "                                                     "
  END IF
  CHDIR "MAIL"
  FileNum% = FREEFILE
  OPEN (("m" + LTRIM$(STR$(Player.MailNum))) + ".dat") FOR APPEND LOCK READ WRITE AS #FileNum%
  PRINT #FileNum%, SelfAlias$
  PRINT #FileNum%, SelfMailNum%
  PRINT #FileNum%, MailMsg1$
  PRINT #FileNum%, MailMsg2$
  PRINT #FileNum%, MailMsg3$
  PRINT #FileNum%, MailMsg4$
  CLOSE #FileNum%
  CHDIR ".."
  CALL CLRMOL(8, 7, 64, 0)
  DispRow% = 9
  DispCenter% = 0
  DispCodes% = 1
  DispFg% = 9
  DispCol% = 8
  DispText$ = "}Mail} Sent!"
  GOSUB DisplayMsg
  GOSUB PressEnter
EndSendMail: END IF
  GOSUB OpenPlayerFile
  GET #FileNum%, PlayerRecNum%, Player
  CLOSE #FileNum%
  KILL (("mailt" + LTRIM$(STR$(NodeNum%))) + ".dat")
  GOTO MainMenu

' --- Recruit Gang Members ($1,000 each, max 10) ---
1400 RecruitMenu:
  AnsiFile$ = "recruit.ans"
  GOSUB ShowAnsi
  IF Player.GangMembers >= 10 THEN
  DispText$ = (("~You currently have~ " + LTRIM$(STR$(Player.GangMembers))) + " ~member(s)~")
  DispFg% = 15
  DispRow% = 8
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  DispText$ = "~You can't~ recruit ~any more gang members~"
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO MainMenu
  END IF
  IF Player.Money < 1000 THEN
  DispText$ = "~You don't have enough~ money ~to recruit any gang members~"
  DispFg% = 15
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO MainMenu
  END IF
  DispText$ = (("~You currently have~ " + LTRIM$(STR$(Player.GangMembers))) + " ~member(s)~")
  DispFg% = 15
  DispRow% = 8
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  FmtBuf$ = STR$(Player.Money)
  GOSUB FormatNumber
  DispText$ = (("~You currently have~ $" + LTRIM$(FmtBuf$)) + " ~on hand~")
  DispFg% = 15
  DispRow% = 9
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  Response$ = "-1"
  DO WHILE VAL(Response$) < 0
  CALL IN.PUT(2, 0, 15, 0, 1, "How many would you like to recruit? ", 15, 0, 11, 9, 1)
  LOOP
  IF VAL(Response$) = 0 THEN
  GOTO MainMenu
  END IF
  IF VAL(Response$) + Player.GangMembers > 10 THEN
  DispText$ = "Sorry...~You can only recruit up to~ 10 ~Gang Members!~"
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO RecruitMenu
  END IF
  RecruitCost% = VAL(Response$) * 1000
  IF RecruitCost% <= Player.Money THEN
  Player.Money = Player.Money - RecruitCost%
  Player.GangMembers = Player.GangMembers + VAL(Response$)
  GOSUB ClampStats
  DispText$ = (("Thank You!  ~You now have~ " + LTRIM$(STR$(Player.GangMembers))) + " ~member(s)~")
  DispRow% = 16
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  ELSE
  DispText$ = "Sorry...~You don't have enough~ money ~for that many Gang Members!~"
  DispRow% = 16
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO RecruitMenu
  END IF
  GOTO MainMenu

' --- Bank Deposit / Withdrawal ---
1500 BankMenu:
  AnsiFile$ = "cops.ans"
  GOSUB ShowAnsi
  FmtBuf$ = STR$(Player.Bank)
  GOSUB FormatNumber
  DispText$ = ("~Money payed so far is~ $" + LTRIM$(FmtBuf$))
  DispFg% = 15
  DispRow% = 8
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  FmtBuf$ = STR$(Player.Money)
  GOSUB FormatNumber
  DispText$ = ("~You currently have~ $" + LTRIM$(FmtBuf$))
  DispRow% = 9
  DispCol% = 9
  GOSUB DisplayMsg
  Response$ = "-1"
  DO UNTIL (VAL(Response$) >= 0 AND VAL(Response$) <= Player.Money)
  CALL CLRMOL(11, 44, 7, 0)
  CALL IN.PUT(7, 0, 15, 0, 1, "How much would you like to pay? : $", 15, 0, 11, 9, 1)
  LOOP
  IF VAL(Response$) = 0 THEN
  GOTO MainMenu
  END IF
  Player.Bank = Player.Bank + VAL(Response$)
  Player.Money = Player.Money - VAL(Response$)
  GOSUB ClampStats
  FmtBuf$ = STR$(Player.Bank)
  GOSUB FormatNumber
  DispText$ = ("The Cops take your money...~Your total payoff is now~ $" + LTRIM$(FmtBuf$))
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO MainMenu

' --- Weapons Shop (WEAPONS.DAT) ---
1600 WeaponShop:
  AnsiFile$ = "weapon.ans"
  GOSUB ShowAnsi
  DispText$ = "(}B})uy a New Weapon (}F})orget it"
  DispFg% = 9
  DispRow% = 10
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  InputRow% = 10
  InputCol% = 40
  DO UNTIL ((UCASE$(Response$) = "B") OR (UCASE$(Response$) = "F"))
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "B" THEN
  AnsiFile$ = "weapscre.ans"
  GOSUB ShowAnsi
  IF Player.WeaponNum = 0 THEN
  DispText$ = ("~Currently you have~ " + RTRIM$(Player.WeaponName))
  DispFg% = 15
  DispRow% = 13
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  ELSE
  DispText$ = ("~Currently you have the~ " + RTRIM$(Player.WeaponName))
  DispFg% = 15
  DispRow% = 13
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  END IF
  FmtBuf$ = STR$(Player.Money)
  GOSUB FormatNumber
  FmtBuyPrice$ = LTRIM$(FmtBuf$)
  DispText$ = ("~You currently have~ $" + FmtBuyPrice$)
  DispFg% = 15
  DispRow% = 14
  GOSUB DisplayMsg
  DispText$ = "Which Weapon?[}Enter Number}] - 0 Quits"
  DispFg% = 9
  DispRow% = 15
  DispCol% = 9
  GOSUB DisplayMsg
  InputRow% = 15
  InputCol% = 47
  Response$ = "-1"
  DO WHILE (VAL(Response$) < 0 OR VAL(Response$) > 5)
  GOSUB GetOneKey
  LOOP
  IF VAL(Response$) = 0 THEN
  GOTO MainMenu
  END IF
  ShopChoice% = VAL(Response$)
  FileNum% = FREEFILE
  OPEN "weapons.dat" FOR RANDOM SHARED AS #FileNum% LEN = LEN(Weapon)
  GET #FileNum%, ShopChoice%, Weapon
  CLOSE #FileNum%
  CALL CLRMOL(13, 9, 60, 0)
  CALL CLRMOL(14, 9, 60, 0)
  CALL CLRMOL(15, 9, 60, 0)
  IF Player.WeaponNum = ShopChoice% THEN
  DispText$ = "Why would you want to }buy} something you }already} have?"
  DispFg% = 9
  DispRow% = 13
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO WeaponShop
  END IF
  IF (Player.WeaponSell + Player.Money) >= Weapon.BuyPrice THEN
  IF Player.WeaponSell > 0 THEN
  FmtBuf$ = STR$(Player.WeaponSell)
  GOSUB FormatNumber
  FmtSellPrice$ = LTRIM$(FmtBuf$)
  DispText$ = ((("}I will buy back your} " + RTRIM$(Player.WeaponName)) + " }for} $") + FmtSellPrice$)
  DispFg% = 9
  DispRow% = 13
  GOSUB DisplayMsg
  END IF
  FmtBuf$ = STR$(Weapon.BuyPrice)
  GOSUB FormatNumber
  DispText$ = ((("}I will sell you the} " + RTRIM$(Weapon.ItemName)) + " }for} $") + LTRIM$(FmtBuf$))
  DispFg% = 9
  DispRow% = 14
  GOSUB DisplayMsg
  DispText$ = "Do you agree? [}Y}/}N}]"
  DispFg% = 11
  DispRow% = 15
  GOSUB DisplayMsg
  InputRow% = 15
  InputCol% = 29
  Response$ = ""
  DO UNTIL ((UCASE$(Response$) = "Y") OR (UCASE$(Response$) = "N"))
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "Y" THEN
  Player.Money = (Player.Money + Player.WeaponSell)
  Player.Money = (Player.Money - Weapon.BuyPrice)
  GOSUB ClampStats
  Player.WeaponNum = ShopChoice%
  Player.WeaponName = Weapon.ItemName
  Player.WeaponSell = Weapon.SellPrice
  Player.Offense = Player.Offense + Weapon.Strength
  DispText$ = ("~Thank You...for your purchase of the~ " + RTRIM$(Weapon.ItemName))
  DispFg% = 11
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO MainMenu
  ELSE
  GOTO MainMenu
  END IF
  ELSE
  DispText$ = "}Sorry...}You don't have enough }money} for that weapon!"
  DispFg% = 11
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  CALL CLRMOL(16, 9, 60, 0)
  CALL CLREOL(23, 1, 0)
  GOTO WeaponShop
  END IF
  END IF
  GOTO MainMenu

' --- Protection / Armor Shop (PROTECT.DAT) ---
1700 ProtectShop:
  AnsiFile$ = "protshop.ans"
  GOSUB ShowAnsi
  DispText$ = "(}B})uy some protection (}F})orget it"
  DispFg% = 9
  DispRow% = 10
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  InputRow% = 10
  InputCol% = 43
  Response$ = ""
  DO UNTIL ((UCASE$(Response$) = "B") OR (UCASE$(Response$) = "F"))
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "B" THEN
  AnsiFile$ = "protect.ans"
  GOSUB ShowAnsi
  IF Player.DefenseNum = 0 THEN
  DispText$ = ("~Currently you have~ " + RTRIM$(Player.DefenseName))
  DispFg% = 15
  DispRow% = 13
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  ELSE
  DispText$ = ("~Currently you have the~ " + RTRIM$(Player.DefenseName))
  DispFg% = 15
  DispRow% = 13
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  END IF
  FmtBuf$ = STR$(Player.Money)
  GOSUB FormatNumber
  FmtBuyPrice$ = LTRIM$(FmtBuf$)
  DispText$ = ("~You currently have~ $" + FmtBuyPrice$)
  DispFg% = 15
  DispRow% = 14
  GOSUB DisplayMsg
  DispText$ = "Which Protection?[}Enter Number}] - 0 Quits"
  DispFg% = 9
  DispRow% = 15
  DispCol% = 9
  GOSUB DisplayMsg
  InputRow% = 15
  InputCol% = 51
  Response$ = "-1"
  DO WHILE (VAL(Response$) < 0 OR VAL(Response$) > 5)
  GOSUB GetOneKey
  LOOP
  IF VAL(Response$) = 0 THEN
  GOTO MainMenu
  END IF
  ShopChoice% = VAL(Response$)
  FileNum% = FREEFILE
  OPEN "protect.dat" FOR RANDOM SHARED AS #FileNum% LEN = LEN(Weapon)
  GET #FileNum%, ShopChoice%, Protect
  CLOSE #FileNum%
  CALL CLRMOL(13, 9, 60, 0)
  CALL CLRMOL(14, 9, 60, 0)
  CALL CLRMOL(15, 9, 60, 0)
  IF Player.DefenseNum = ShopChoice% THEN
  DispText$ = "Why would you want to }buy} something you }already} have?"
  DispFg% = 9
  DispRow% = 13
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO ProtectShop
  END IF
  IF (Player.DefenseSell + Player.Money) >= Protect.BuyPrice THEN
  IF Player.DefenseSell > 0 THEN
  FmtBuf$ = STR$(Player.DefenseSell)
  GOSUB FormatNumber
  FmtSellPrice$ = LTRIM$(FmtBuf$)
  DispText$ = ((("}I will buy back your} " + RTRIM$(Player.DefenseName)) + " }for} $") + FmtSellPrice$)
  DispFg% = 9
  DispRow% = 13
  GOSUB DisplayMsg
  END IF
  FmtBuf$ = STR$(Protect.BuyPrice)
  GOSUB FormatNumber
  DispText$ = ((("}I will sell you the} " + RTRIM$(Protect.ItemName)) + " }for} $") + LTRIM$(FmtBuf$))
  DispFg% = 9
  DispRow% = 14
  GOSUB DisplayMsg
  DispText$ = "Do you agree? [}Y}/}N}]"
  DispFg% = 11
  DispRow% = 15
  GOSUB DisplayMsg
  InputRow% = 15
  InputCol% = 29
  Response$ = ""
  DO UNTIL ((UCASE$(Response$) = "Y") OR (UCASE$(Response$) = "N"))
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "Y" THEN
  Player.Money = (Player.Money + Player.DefenseSell)
  Player.Money = (Player.Money - Protect.BuyPrice)
  GOSUB ClampStats
  Player.DefenseNum = ShopChoice%
  Player.DefenseName = Protect.ItemName
  Player.DefenseSell = Protect.SellPrice
  Player.Defense = Player.Defense + Protect.Strength
  DispText$ = ("~Thank You...for your purchase of the~ " + RTRIM$(Protect.ItemName))
  DispFg% = 11
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO MainMenu
  ELSE
  GOTO MainMenu
  END IF
  ELSE
1800 DispText$ = "}Sorry...}You don't have enough }money} for that protection!"
  DispFg% = 11
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  CALL CLRMOL(16, 9, 60, 0)
  CALL CLREOL(23, 1, 0)
  GOTO ProtectShop
  END IF
  END IF
  GOTO MainMenu

' --- Street Punk Fight Encounter ---
1900 FindPunkFight:
  IF Player.PunkFights = 0 THEN
  GOTO FightAgainCheck
  END IF
  RANDOMIZE TIMER
  PunkPick% = INT(RND * 20) + 1
  EnemyHealth% = 100
  PunkStatus% = 0
  PageIdx% = 0
  FileNum% = FREEFILE
  OPEN "punks.dat" FOR INPUT SHARED AS #FileNum%
  DO WHILE PageIdx% < PunkPick%
  INPUT #FileNum%, EnemyAlias$
  PageIdx% = PageIdx% + 1
  LOOP
  CLOSE #FileNum%

' --- Street Fight Menu ---
2000 FightMenu:
  IF Player.PunkFights = 0 THEN
  GOTO FightAgainCheck
  END IF
  AnsiFile$ = "fight.ans"
  GOSUB ShowAnsi
  DispCenter% = 0
  DispCodes% = 0
  DispFg% = 11
  DispRow% = 5
  DispCol% = 21
  DispText$ = (LTRIM$(STR$(Player.Health)) + "%")
  GOSUB DisplayMsg
  DispRow% = 6
  DispCol% = 23
  DispText$ = (LTRIM$(STR$(EnemyHealth%)) + "%")
  GOSUB DisplayMsg
  DispRow% = 5
  DispCol% = 68
  DispText$ = LTRIM$(STR$(Player.PunkFights))
  GOSUB DisplayMsg
  DispCodes% = 1
  DispFg% = 15
  DispText$ = ("~You encounter~ " + RTRIM$(EnemyAlias$))
  DispRow% = 8
  DispCol% = 9
  GOSUB DisplayMsg
  DispFg% = 9
  DispRow% = 12
  DispText$ = "[}F}]ight Him / [}H}]ospital / [}C}]hicken Out"
  GOSUB DisplayMsg
  Response$ = ""
  DO UNTIL (((UCASE$(Response$) = "F") OR (UCASE$(Response$) = "H")) OR (UCASE$(Response$) = "C"))
  InputRow% = 12
  InputCol% = 49
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "F" THEN
  ELSEIF UCASE$(Response$) = "H" THEN
  FromFightFlag$ = "Y"
  GOTO GhettoHospital
  ELSE
  FromFightFlag$ = "N"
  GOTO MainMenu
  END IF
  AnsiFile$ = "fight.ans"
  GOSUB ShowAnsi
  DispFg% = 11
  DispRow% = 5
  DispCol% = 68
  DispCodes% = 0
  DispText$ = LTRIM$(STR$(Player.PunkFights))
  GOSUB DisplayMsg
2100 PunkCombatStart:
  RANDOMIZE TIMER
  CombatRoll% = INT(RND * 100) + 1
  IF Player.Level = 1 THEN
  PunkReward% = INT(RND * 1000) + 1
  PunkOffense% = INT(RND * 135) + 1
  PunkDefense% = INT(RND * 135) + 1
  CritThreshold% = 3
  ELSEIF Player.Level = 2 THEN
  PunkReward% = INT(RND * 1500) + 1
  PunkOffense% = INT(RND * 280) + 1
  PunkDefense% = INT(RND * 280) + 1
  CritThreshold% = 4
  ELSEIF Player.Level = 3 THEN
  PunkReward% = INT(RND * 2000) + 1
  PunkOffense% = INT(RND * 330) + 1
  PunkDefense% = INT(RND * 330) + 1
  CritThreshold% = 5
  ELSEIF Player.Level = 4 THEN
  PunkReward% = INT(RND * 2500) + 1
  PunkOffense% = INT(RND * 590) + 1
  PunkDefense% = INT(RND * 590) + 1
  CritThreshold% = 6
  ELSEIF Player.Level = 5 THEN
  PunkReward% = INT(RND * 3000) + 1
  PunkOffense% = INT(RND * 590) + 1
  PunkDefense% = INT(RND * 590) + 1
  CritThreshold% = 6
  ELSEIF Player.Level = 6 THEN
  PunkReward% = INT(RND * 3500) + 1
  PunkOffense% = INT(RND * 940) + 1
  PunkDefense% = INT(RND * 940) + 1
  CritThreshold% = 7
  ELSEIF Player.Level = 7 THEN
  PunkReward% = INT(RND * 4000) + 1
  PunkOffense% = INT(RND * 940) + 1
  PunkDefense% = INT(RND * 940) + 1
  CritThreshold% = 7
  ELSEIF Player.Level = 8 THEN
  PunkReward% = INT(RND * 4500) + 1
  PunkOffense% = INT(RND * 1240) + 1
  PunkDefense% = INT(RND * 1240) + 1
  CritThreshold% = 8
  ELSEIF Player.Level = 9 THEN
  PunkReward% = INT(RND * 5000) + 1
  PunkOffense% = INT(RND * 1240) + 1
  PunkDefense% = INT(RND * 1240) + 1
  CritThreshold% = 9
  ELSE
  PunkReward% = INT(RND * 5500) + 1
  PunkOffense% = INT(RND * 1340) + 1
  PunkDefense% = INT(RND * 1340) + 1
  CritThreshold% = 10
  END IF
  IF PunkStatus% = 0 THEN
  GOTO PunkCombatRound
  END IF
  DispCenter% = 0
  DispCodes% = 0
  DispFg% = 11
  DispRow% = 5
  DispCol% = 21
  DispText$ = (LTRIM$(STR$(Player.Health)) + "%")
  GOSUB DisplayMsg
  DispRow% = 6
  DispCol% = 23
  DispText$ = (LTRIM$(STR$(EnemyHealth%)) + "%")
  GOSUB DisplayMsg
  DispFg% = 9
  DispRow% = 16
  DispCenter% = 1
  DispCodes% = 1
  DispText$ = "[}A}]ttack  /  [}R}]un For your Life"
2200 GOSUB DisplayMsg
  DispCenter% = 0
  Response$ = ""
  DO UNTIL ((UCASE$(Response$) = "R") OR (UCASE$(Response$) = "A"))
  InputRow% = 16
  InputCol% = 56
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "R" THEN
  Player.PunkFights = Player.PunkFights - 1
  FromFightFlag$ = "N"
  GOTO MainMenu
  END IF
  CALL CLEARBUFFER(0)
  CALL CLRMOL(10, 9, 65, 0)
  CALL CLRMOL(9, 9, 60, 0)
2300 PunkCombatRound:
  DispRow% = 10
  DispCol% = 9
  DispCodes% = 1
  DispFg% = 12
  IF ((PunkOffense% > Player.Offense) AND (PunkDefense% > Player.Defense)) THEN
  IF CombatRoll% < 10 THEN
  EnemyDamage% = 40
  DispText$ = (((RTRIM$(EnemyAlias$) + " }hits you} BIG TIME }for a} ") + LTRIM$(STR$(EnemyDamage%))) + " }health decrease!}")
  ELSE
  EnemyDamage% = INT(RND * 30) + 1
  DispText$ = (((RTRIM$(EnemyAlias$) + " }hits you for a} ") + LTRIM$(STR$(EnemyDamage%))) + " }health decrease!}")
  END IF
  Player.Health = Player.Health - EnemyDamage%
  END IF
  IF ((PunkOffense% < Player.Offense) AND (PunkDefense% < Player.Defense)) THEN
  PlayerDamage% = INT(RND * 30) + 1
  DispFg% = 11
  DispText$ = (((("}You hit} " + RTRIM$(EnemyAlias$)) + " }for a} ") + LTRIM$(STR$(PlayerDamage%))) + " }health decrease!}")
  EnemyHealth% = EnemyHealth% - PlayerDamage%
  END IF
  IF ((PunkOffense% >= Player.Offense) AND (PunkDefense% <= Player.Defense)) THEN
  IF CombatRoll% < 10 THEN
  EnemyDamage% = INT(RND * 30) + 1
  DispText$ = (((RTRIM$(EnemyAlias$) + " }hits you} BIG TIME }for a} ") + LTRIM$(STR$(EnemyDamage%))) + " }health decrease!}")
  ELSE
  EnemyDamage% = INT(RND * 20) + 1
  DispText$ = (((RTRIM$(EnemyAlias$) + " }hits you for a} ") + LTRIM$(STR$(EnemyDamage%))) + " }health decrease!}")
  END IF
  Player.Health = Player.Health - EnemyDamage%
  GOTO PunkCombatShow
  END IF
  IF ((PunkOffense% <= Player.Offense) AND (PunkDefense% >= Player.Defense)) THEN
  PlayerDamage% = INT(RND * 30) + 1
  DispFg% = 11
  DispText$ = (((("}You hit} " + RTRIM$(EnemyAlias$)) + " }for a} ") + LTRIM$(STR$(PlayerDamage%))) + " }health decrease!}")
  EnemyHealth% = EnemyHealth% - PlayerDamage%
  END IF
  IF (((Player.Offense > PunkOffense%) AND (Player.Defense > PunkDefense%)) AND (CombatRoll% >= CritThreshold%)) THEN
  PlayerDamage% = INT(RND * 40) + 1
  DispFg% = 11
  DispText$ = (((("}You hit} " + RTRIM$(EnemyAlias$)) + " }for a} ") + LTRIM$(STR$(PlayerDamage%))) + " }health decrease!}")
  EnemyHealth% = EnemyHealth% - PlayerDamage%
  END IF
  IF (((Player.Offense > PunkOffense%) AND (Player.Defense > PunkDefense%)) AND (CombatRoll% < CritThreshold%)) THEN
  EnemyDamage% = INT(RND * 100) + 1
  DispFg% = 12
  DispText$ = (((RTRIM$(EnemyAlias$) + " }surprises you for a} ") + LTRIM$(STR$(EnemyDamage%))) + " }health decrease!}")
  Player.Health = Player.Health - EnemyDamage%
  END IF
PunkCombatShow:
  GOSUB DisplayMsg
  IF Player.Health <= 0 THEN
  CALL CLRMOL(9, 9, 60, 0)
  CALL CLRMOL(16, 9, 60, 0)
  CALL CLRMOL(5, 21, 5, 0)
  DispFg% = 11
  DispRow% = 5
  DispCol% = 21
  DispText$ = "0%"
  GOSUB DisplayMsg
  DispFg% = 12
  DispRow% = 12
  DispCol% = 9
  DispText$ = (("You have been killed by @" + RTRIM$(EnemyAlias$)) + "@")
  GOSUB DisplayMsg
  DispRow% = 13
  DispText$ = "You'll have to wait until tomorrow for a rematch!"
  GOSUB DisplayMsg
  Player.Dead = "Y"
  Player.Health = 0
  GOSUB PressEnter
  GOTO SaveAndExit
  END IF
  IF EnemyHealth% <= 0 THEN
  CALL CLRMOL(9, 9, 60, 0)
  CALL CLRMOL(16, 9, 60, 0)
  CALL CLRMOL(6, 23, 5, 0)
  DispFg% = 11
  DispRow% = 6
  DispCol% = 23
  DispText$ = "0%"
  GOSUB DisplayMsg
  DispFg% = 11
  DispRow% = 12
  DispCol% = 9
  DispText$ = ("~You have killed~ " + RTRIM$(EnemyAlias$))
  GOSUB DisplayMsg
  FmtBuf$ = STR$(PunkReward%)
  GOSUB FormatNumber
  DispFg% = 15
  DispRow% = 13
  DispText$ = ("~You search his dead body and find $~" + LTRIM$(FmtBuf$))
  GOSUB DisplayMsg
  Player.Money = (PunkReward% + Player.Money)
  GOSUB ClampStats
  RANDOMIZE TIMER
  Player.Experience = Player.Experience + INT(RND * 1000) + 1
  Player.PunkFights = Player.PunkFights - 1
  GOSUB PressEnter
  GOTO FindPunkFight
  END IF
2400 FightAgainCheck:
  IF Player.PunkFights = 0 THEN
  CALL CLRSCRN(0)
  DispFg% = 9
  DispCenter% = 1
  DispRow% = 12
  DispCodes% = 1
  DispText$ = "You are very }tired} after all of your }fights} today!"
  GOSUB DisplayMsg
  DispRow% = 13
  DispText$ = "You will be able to }fight} more punks }tomorrow}!"
  FromFightFlag$ = "N"
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO MainMenu
  END IF
  PunkStatus% = 1
  CALL CLRMOL(5, 21, 5, 0)
  CALL CLRMOL(6, 23, 5, 0)
  DispCenter% = 0
  DispCodes% = 0
  DispFg% = 11
  DispRow% = 5
  DispCol% = 21
  DispText$ = (LTRIM$(STR$(Player.Health)) + "%")
  GOSUB DisplayMsg
  DispRow% = 6
  DispCol% = 23
  DispText$ = (LTRIM$(STR$(EnemyHealth%)) + "%")
  GOSUB DisplayMsg
  GOTO PunkCombatStart

' --- Top Gangsters Ranked Scoreboard ---
2500 ListPlayers:
  AnsiFile$ = "listpl.ans"
  GOSUB ShowAnsi
  DispRow% = 5
  DispFg% = 11
  ScoreRow% = 0
  GOSUB OpenPlayerFile
  PUT #FileNum%, PlayerRecNum%, Player
  ScoreCount% = (LOF(FileNum%) \ 154)
  IF EXISTS(((("temp" + LTRIM$(STR$(NodeNum%))) + ".dat") + CHR$(0))) = 0 THEN
  KILL (("temp" + LTRIM$(STR$(NodeNum%))) + ".dat")
  END IF
  TempFile% = FREEFILE
  OPEN (("temp" + LTRIM$(STR$(NodeNum%))) + ".dat") FOR RANDOM LOCK READ WRITE AS #TempFile% LEN = LEN(SortRec)
  SortIdx% = 1
  FOR SortIdx% = 1 TO ScoreCount%
  GET #FileNum%, SortIdx%, Player
  SortRec.GangAlias = RTRIM$(Player.GangAlias)
  SortRec.Experience = Player.Experience
  SortRec.Level = Player.Level
  SortRec.Pad1 = Player.Dead
  SortRec.Dead = Player.InUse
  PUT #TempFile%, SortIdx%, SortRec
  NEXT
  CLOSE #FileNum%
  ScoreCount% = (LOF(TempFile%) \ 28)
  BestExp& = 1
  SortIdx% = 1
  RankIdx% = 1
  FOR RankIdx% = 1 TO ScoreCount%
  DO WHILE SortIdx% <= ScoreCount%
  GET #TempFile%, SortIdx%, SortRec
  IF ((SortRec.Experience >= BestExp&) AND (SortRec.Experience > 0)) THEN
  FmtBuf$ = STR$(SortRec.Experience)
  BestAlias$ = SortRec.GangAlias
  BestExp& = SortRec.Experience
  BestLevel$ = STR$(SortRec.Level)
  BestRecNum% = SortIdx%
  END IF
  SortIdx% = SortIdx% + 1
  LOOP
  IF BestAlias$ = PrevBestAlias$ THEN
  GOTO NextRankedPlayer
  ELSE
  PrevBestAlias$ = BestAlias$
  END IF
  GET #TempFile%, BestRecNum%, SortRec
  SortRec.Experience = 0
  PUT #TempFile%, BestRecNum%, SortRec
  IF ScoreRow% > 17 THEN
  GOSUB PressEnter
  AnsiFile$ = "listpl.ans"
  GOSUB ShowAnsi
  DispRow% = 5
  ScoreRow% = 0
  END IF
  DispText$ = BestAlias$
  DispCol% = 2
  GOSUB DisplayMsg
  GOSUB FormatNumber
  DispText$ = FmtBuf$
  DispCol% = 29
  GOSUB DisplayMsg
  DispText$ = BestLevel$
  IF LEN(LTRIM$(BestLevel$)) < 2 THEN
  DispCol% = 54
  ELSE
  DispCol% = 53
  END IF
  GOSUB DisplayMsg
  IF SortRec.Pad1 = "Y" THEN
  StatusText$ = "Dead"
  StatusColor% = 12
  ELSE
  StatusText$ = "Alive"
  StatusColor% = 15
  END IF
  DispText$ = StatusText$
  DispCol% = 68
  DispFg% = StatusColor%
  GOSUB DisplayMsg
  IF SortRec.Dead = "Y" THEN
  DispFg% = 12
  DispCol% = 76
  DispCodes% = 1
  DispText$ = "^On^"
  GOSUB DisplayMsg
  DispCodes% = 0
  END IF
  DispFg% = 11
  DispRow% = DispRow% + 1
  ScoreRow% = ScoreRow% + 1
  BestExp& = 1
  SortIdx% = 1
NextRankedPlayer:
  NEXT
  CLOSE #TempFile%
  KILL (("temp" + LTRIM$(STR$(NodeNum%))) + ".dat")
  GOSUB OpenPlayerFile
  GET #FileNum%, PlayerRecNum%, Player
  Player.InUse = "Y"
  CLOSE #FileNum%
  GOSUB PressEnter
  GOTO MainMenu

' --- Ghetto Hospital (Heal $5/HP) ---
2600 GhettoHospital:
  AnsiFile$ = "ghetto.ans"
  GOSUB ShowAnsi
  DispText$ = (("~Your Health is currently at~ " + LTRIM$(STR$(Player.Health))) + "%")
  DispFg% = 15
  DispRow% = 8
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  IF Player.Health = 100 THEN
  DispText$ = "~You look~ fine ~to us, Pal!  Quit wasting our time!~"
  DispFg% = 15
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  IF FromFightFlag$ = "Y" THEN
  GOTO FightMenu
  ELSE
  GOTO MainMenu
  END IF
  END IF
  IF Player.Money < 5 THEN
  DispText$ = "Sorry...~You don't have enough~ money ~for our services!~"
  DispFg% = 15
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  IF FromFightFlag$ = "Y" THEN
  GOTO FightMenu
  ELSE
  GOTO MainMenu
  END IF
  END IF
  DispText$ = "[}H}]eal As Much As Possible / [}F}]orget It"
  DispFg% = 9
  DispRow% = 10
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  Response$ = ""
  InputRow% = 10
  InputCol% = 50
  DO UNTIL ((UCASE$(Response$) = "H") OR (UCASE$(Response$) = "F"))
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "H" THEN
  HealthNeeded% = (100 - Player.Health)
  HealCost% = (5 * HealthNeeded%)
  IF HealCost% > Player.Money THEN
  AffordableHp% = (Player.Money \ 5)
  Player.Health = Player.Health + AffordableHp%
  Player.Money = Player.Money - (5 * AffordableHp%)
  GOSUB ClampStats
  ELSE
  Player.Health = 100
  Player.Money = Player.Money - HealCost%
  GOSUB ClampStats
  END IF
  ELSE
  IF FromFightFlag$ = "Y" THEN
  GOTO FightMenu
  ELSE
  GOTO MainMenu
  END IF
  END IF
3000 DispText$ = (("Thank You!  ~Your Health is now at~ " + LTRIM$(STR$(Player.Health))) + "%")
  DispFg% = 15
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  IF FromFightFlag$ = "Y" THEN
  GOTO FightMenu
  ELSE
  GOTO MainMenu
  END IF

' --- Player-vs-Player Gang Attack ---
3100 AttackPlayerMenu:
  IF Player.PlayerFights = 0 THEN
  CALL CLRSCRN(0)
  DispText$ = "}You decide...}to lay off the robberies for today!"
  DispFg% = 9
  DispRow% = 12
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO MainMenu
  END IF
  AnsiFile$ = "knockove.ans"
  GOSUB ShowAnsi
  RANDOMIZE TIMER
  RobRoll% = INT(RND * 100) + 1
  RANDOMIZE TIMER
  RobLoot& = INT(RND * 500) + 1
  RobLoot& = (Player.Level * RobLoot&)
  RANDOMIZE TIMER
  RobEvent% = INT(RND * 10) + 1
  RANDOMIZE TIMER
  StorePick% = INT(RND * 20) + 1
  RANDOMIZE TIMER
  CopRoll% = INT(RND * 100) + 1
  StoreIdx% = 1
  FileNum% = FREEFILE
  OPEN "ripoff.dat" FOR INPUT SHARED AS #FileNum%
  DO WHILE StoreIdx% < StorePick%
  INPUT #FileNum%, StoreName$
  StoreIdx% = StoreIdx% + 1
  LOOP
  CLOSE #FileNum%
  DispText$ = ("~You head into~ " + RTRIM$(StoreName$))
  DispFg% = 15
  DispRow% = 8
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  IF RobEvent% > 5 THEN
  DispText$ = "~The clerk is~ alone ~in the store!~  What ~do you do?~"
  ELSE
  DispText$ = "~There are other~ people ~in the store!~  What ~do you do?~"
  END IF
  DispRow% = 10
  DispCol% = 9
  GOSUB DisplayMsg
  DispText$ = "[}R}]ob The Store / [}F}]orget It"
  DispFg% = 9
  DispRow% = 12
  DispCol% = 9
3200 GOSUB DisplayMsg
  InputRow% = 12
  InputCol% = 39
  Response$ = ""
  DO UNTIL ((UCASE$(Response$) = "R") OR (UCASE$(Response$) = "F"))
  GOSUB GetOneKey
  LOOP
  IF ((((UCASE$(Response$) = "R") AND (CopRoll% < 10)) AND (Player.Level > 2)) AND (Player.Bank < 10000)) THEN
  DispText$ = "}Too Bad...}The Cops show up and bust you!"
  DispFg% = 12
  DispRow% = 13
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  RobGangLost% = INT(RND * Player.GangMembers) + 1
  RobMoneyLost& = INT(RND * Player.Money) + 1
  DispText$ = "Avoid the hassle and }Pay} the Cops }off} next time!"
  DispFg% = 9
  DispRow% = 16
  DispCol% = 9
  GOSUB DisplayMsg
  Player.PlayerFights = Player.PlayerFights - 1
  IF Player.Money > 0 THEN
  FmtBuf$ = STR$(RobMoneyLost&)
  GOSUB FormatNumber
  DispText$ = ("~You have to pay a fine of $~" + LTRIM$(FmtBuf$))
  DispFg% = 15
  DispRow% = 15
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  Player.Money = (Player.Money - RobMoneyLost&)
  GOSUB ClampStats
  END IF
  IF Player.GangMembers > 0 THEN
  DispText$ = (LTRIM$(STR$(RobGangLost%)) + " ~gang member(s) are taken away to jail...~")
  DispFg% = 15
  DispRow% = 14
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  Player.GangMembers = Player.GangMembers - RobGangLost%
  GOSUB ClampStats
  END IF
  GOSUB PressEnter
  GOTO MainMenu
  END IF
  IF ((UCASE$(Response$) = "R") AND (RobRoll% > 20)) THEN
  DispText$ = "Success!"
  DispFg% = 12
  DispRow% = 14
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 0
  GOSUB DisplayMsg
  DispText$ = "You manage to overpower the clerk and rip off"
  DispFg% = 9
  DispRow% = 15
  GOSUB DisplayMsg
  CALL DE.LAY(1)
  FmtBuf$ = STR$(RobLoot&)
  GOSUB FormatNumber
  DispText$ = ("$" + LTRIM$(FmtBuf$))
  DispFg% = 15
  DispCol% = 55
  GOSUB DisplayMsg
  Player.Money = (Player.Money + RobLoot&)
  GOSUB ClampStats
  Player.Experience = Player.Experience + INT(RND * 1500) + 1
  Player.PlayerFights = Player.PlayerFights - 1
  GOSUB PressEnter
  END IF
  IF ((UCASE$(Response$) = "R") AND (RobRoll% < 20)) THEN
  DispText$ = "Oh No..."
  DispFg% = 12
  DispRow% = 14
  DispCol% = 9
  GOSUB DisplayMsg
  DispText$ = "The clerk overpowers you and runs you out of the store!"
  DispFg% = 9
  DispRow% = 15
  GOSUB DisplayMsg
  Player.PlayerFights = Player.PlayerFights - 1
  GOSUB PressEnter
  END IF
  GOTO MainMenu

' --- Martial Arts / Level Training Master ---
3300 TrainMaster:
  TrainExpNeed& = 0
  TrainCost& = 0
  AnsiFile$ = "level.ans"
  GOSUB ShowAnsi
  IF Player.Level = 10 THEN
  DispText$ = "}Hey...}You're already at the TOP level!"
  DispFg% = 9
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO MainMenu
  END IF
  NextLevelExp& = 10000
  IF Player.Level > 1 THEN
  LevelStepExp& = 40000& * (Player.Level - 1)
  NextLevelExp& = (NextLevelExp& + LevelStepExp&)
  END IF
  TrainExpNeed& = (NextLevelExp& - Player.Experience)
  IF TrainExpNeed& <= 0 THEN
  TrainExpNeed& = 0
  END IF
  FmtBuf$ = STR$(TrainExpNeed&)
  GOSUB FormatNumber
  DispText$ = (("~You need~ " + LTRIM$(FmtBuf$)) + " ~points to go to the Next Level!~")
  DispFg% = 15
  DispRow% = 8
  DispCol% = 9
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  ExpRemaining& = NextLevelExp&
  TrainCost& = (ExpRemaining& - Player.Money)
  IF TrainCost& <= 0 THEN
  TrainCost& = 0
  END IF
  FmtBuf$ = STR$(TrainCost&)
  GOSUB FormatNumber
  DispText$ = (("~You need $~" + LTRIM$(FmtBuf$)) + " ~to go to the Next Level!~")
  DispRow% = 9
  DispCol% = 9
  GOSUB DisplayMsg
  IF ((TrainExpNeed& = 0) AND (TrainCost& = 0)) THEN
  DispText$ = ("~You are currently at level~ " + LTRIM$(STR$(Player.Level)))
  DispRow% = 10
  DispCol% = 9
  GOSUB DisplayMsg
  DispText$ = "Do you wish to pay to go to the next level? [}Y}/}N}]"
  DispFg% = 9
  DispRow% = 11
  DispCol% = 9
  GOSUB DisplayMsg
  InputRow% = 11
  InputCol% = 58
  Response$ = ""
  DO UNTIL ((UCASE$(Response$) = "Y") OR (UCASE$(Response$) = "N"))
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "Y" THEN
  IF ((RegFlag$ = "N") AND (Player.Level = 2)) THEN
  AnsiFile$ = "noreg.ans"
  GOSUB ShowAnsi
  GOSUB PressEnter
  Player.LastPlayed = "01-01-1990"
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
  GOSUB OpenPlayerFile
  PUT #FileNum%, PlayerRecNum%, Player
  CLOSE #FileNum%
  GOTO LoadPlayerFile
  END IF
  Player.Level = Player.Level + 1
  Player.Money = (Player.Money + -10000)
  GOSUB ClampStats
  Player.Offense = Player.Offense + 100
  Player.Defense = Player.Defense + 100
  Player.Experience = (Player.Experience + 1000)
  GOSUB OpenPlayerFile
  PUT #FileNum%, PlayerRecNum%, Player
  CLOSE #FileNum%
  DispText$ = "Attack Strength raised by }100}"
  DispFg% = 9
  DispRow% = 14
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  DispText$ = "Defensive Strength raised by }100}"
  DispRow% = 15
  GOSUB DisplayMsg
  DispText$ = ("Thank You!  ~You are now at level~ " + LTRIM$(STR$(Player.Level)))
  DispFg% = 15
  DispRow% = 16
  GOSUB DisplayMsg
  Player.Bank = 0
  ELSE
  GOTO MainMenu
  END IF
  END IF
  GOSUB PressEnter
  GOTO MainMenu

' --- Display Current Gangster Statistics ---
3400 ShowStats:
  AnsiFile$ = "stat.ans"
  GOSUB ShowAnsi
  DispText$ = RTRIM$(Player.GangAlias)
  DispFg% = 11
  DispRow% = 5
  DispCol% = 27
  DispCenter% = 0
  DispCodes% = 0
  GOSUB DisplayMsg
  FmtBuf$ = STR$(Player.Experience)
  GOSUB FormatNumber
  DispText$ = LTRIM$(FmtBuf$)
  DispRow% = 6
  DispCol% = 27
  GOSUB DisplayMsg
  FmtBuf$ = STR$(Player.Bank)
  GOSUB FormatNumber
  DispText$ = LTRIM$(FmtBuf$)
  DispRow% = 7
  DispCol% = 28
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(Player.PunkFights))
  DispRow% = 8
  DispCol% = 27
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(Player.BossVisits))
  DispRow% = 9
  DispCol% = 27
  GOSUB DisplayMsg
  DispText$ = (LTRIM$(STR$(Player.Health)) + "%")
  DispRow% = 10
  DispCol% = 27
  GOSUB DisplayMsg
  FmtBuf$ = STR$(Player.Money)
  GOSUB FormatNumber
  DispText$ = LTRIM$(FmtBuf$)
  DispRow% = 11
  DispCol% = 28
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(Player.PlayerFights))
  DispRow% = 12
  DispCol% = 27
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(Player.Level))
  DispRow% = 13
  DispCol% = 27
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(Player.GangMembers))
  DispRow% = 14
  DispCol% = 27
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(Player.BlackjackHands))
  DispRow% = 15
  DispCol% = 27
  GOSUB DisplayMsg
  DispText$ = LTRIM$(Player.WeaponName)
  DispFg% = 11
  DispRow% = 14
  DispCol% = 51
  GOSUB DisplayMsg
  DispText$ = LTRIM$(Player.DefenseName)
  DispRow% = 15
  DispCol% = 52
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(Player.StoreRobs))
  DispRow% = 16
  DispCol% = 27
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO MainMenu

' --- Visit the Crime Boss (Number Guessing Bonus) ---
3500 VisitTheBoss:
  IF Player.BossVisits = 0 THEN
  CALL CLRSCRN(0)
  DispText$ = "}The Boss is sleeping now...}He won't see you again today!"
  DispFg% = 9
  DispRow% = 12
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO MainMenu
  END IF
  AnsiFile$ = "gangplay.ans"
  GOSUB ShowAnsi
  BossRow% = 11
  BossTries% = 0
  DispText$ = RTRIM$(Player.GangAlias)
  DispFg% = 9
  DispRow% = 6
  DispCol% = 16
  DispCenter% = 0
  DispCodes% = 0
  GOSUB DisplayMsg
  RANDOMIZE TIMER
  BossSecret% = INT(RND * 20) + 1
  Player.BossVisits = Player.BossVisits - 1
  DO WHILE BossTries% <> 3
  InputRow% = BossRow%
  InputCol% = 16
  InputMaxLen% = 2
  InputFg% = 15
  Response$ = "21"
  DO WHILE (VAL(Response$) <= 0 OR VAL(Response$) > 20)
  CALL CLRMOL(InputRow%, InputCol%, 2, 0)
  GOSUB GetLineInput
  LOOP
  IF VAL(Response$) = BossSecret% THEN
  DispText$ = "}<-} You got it!"
  DispFg% = 12
  DispRow% = BossRow%
  DispCol% = 29
  DispCodes% = 1
  GOSUB DisplayMsg
  GOTO BossLevelCheck
  END IF
  IF VAL(Response$) > BossSecret% THEN
  DispText$ = "}<-} The number is }Lower} than that!"
  DispFg% = 9
  DispRow% = BossRow%
  DispCol% = 29
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  END IF
  IF VAL(Response$) < BossSecret% THEN
  DispText$ = "}<-} The number is }Higher} than that!"
  DispFg% = 9
  DispRow% = BossRow%
  DispCol% = 29
  DispCenter% = 0
  DispCodes% = 1
  GOSUB DisplayMsg
  END IF
  BossRow% = BossRow% + 2
  BossTries% = BossTries% + 1
  LOOP
  DispText$ = "}I am sorry my friend...}I cannot give you anything this time!"
  DispFg% = 9
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO MainMenu
3600 BossLevelCheck:
  IF Player.Level = 10 THEN
  AnsiFile$ = "gangwin.ans"
  GOSUB ShowAnsi
  DispText$ = RTRIM$(Player.GangAlias)
  DispFg% = 9
  DispRow% = 6
  DispCol% = 24
  DispCenter% = 0
  DispCodes% = 0
  GOSUB DisplayMsg
  GOSUB PressEnter
  DispText$ = "Hang on for a sec...}Reseting your stats!}"
  DispFg% = 9
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  CALL DE.LAY(2)
  NewPlayerFlag$ = "Y"
  GOTO InitNewPlayer
  END IF
  IF Player.GangMembers = 0 THEN
  DispText$ = "}Sorry...No Gang Members...}I cannot give you anything this time!"
  DispFg% = 9
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO MainMenu
  END IF
  BossBonus& = (200 * Player.GangMembers)
  Player.Experience = (Player.Experience + 5000)
  Player.Money = (Player.Money + BossBonus&)
  GOSUB ClampStats
  FmtBuf$ = STR$(BossBonus&)
  GOSUB FormatNumber
  DispText$ = (((("~Since you have~ " + LTRIM$(STR$(Player.GangMembers))) + " ~Gang Member(s)...I award you $~") + LTRIM$(FmtBuf$)) + "~!~")
  DispFg% = 15
  DispRow% = 16
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO MainMenu

' --- Display Instruction Screens (INSTRUC1..5.ANS) ---
3700 ShowInstructions:
  PageIdx% = 1
  DO WHILE PageIdx% < 6
  AnsiFile$ = (("instruc" + LTRIM$(STR$(PageIdx%))) + ".ans")
  GOSUB ShowAnsi
  GOSUB PressEnter
  PageIdx% = PageIdx% + 1
  LOOP
  GOTO MainMenu

' --- The Bar (Blackjack, Bartender Tips, Restroom Wall) ---
3800 TheBarMenu:
  AnsiFile$ = "thebar.ans"
  GOSUB ShowAnsi
  InputRow% = 15
  InputCol% = 48
  Response$ = ""
  DO UNTIL ((((UCASE$(Response$) = "P") OR (UCASE$(Response$) = "T")) OR (UCASE$(Response$) = "R")) OR (UCASE$(Response$) = "L"))
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "P" THEN
  AnsiFile$ = "blackins.ans"
  GOSUB ShowAnsi
  GOSUB PressEnter
  GOTO BlackjackTable
  ELSEIF UCASE$(Response$) = "T" THEN
  GOTO BartenderTips
  ELSEIF UCASE$(Response$) = "R" THEN
  GOTO RestroomWall
  ELSE
  GOTO MainMenu
  END IF

' --- Bar Blackjack Mini-Game ---
3900 BlackjackTable:
  PlayerTotal% = 0
  DealerTotal% = 0
  IF Player.BlackjackHands = 0 THEN
  CALL CLRSCRN(0)
  DispText$ = "}Sorry...}The Dealer has shut down for the day!"
  DispFg% = 9
  DispRow% = 11
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO TheBarMenu
  END IF
  IF Player.Money = 0 THEN
  CALL CLRSCRN(0)
  DispText$ = "}Sorry...}You don't have any money to play with!"
  DispFg% = 9
  DispRow% = 12
  DispCol% = 0
  DispCenter% = 1
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO TheBarMenu
  END IF
  AnsiFile$ = "black1.ans"
  GOSUB ShowAnsi
  FmtBuf$ = STR$(Player.Money)
  GOSUB FormatNumber
  DispText$ = LTRIM$(FmtBuf$)
  DispFg% = 15
  DispRow% = 11
  DispCol% = 28
  DispCenter% = 0
  DispCodes% = 0
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(Player.BlackjackHands))
  DispRow% = 13
  DispCol% = 20
  GOSUB DisplayMsg
  Response$ = "-1"
  InputMaxLen% = 7
  InputFg% = 15
  InputRow% = 9
  InputCol% = 43
  DO WHILE (VAL(Response$) < 0 OR VAL(Response$) > Player.Money)
  CALL CLRMOL(9, 43, 7, 0)
  GOSUB GetLineInput
  LOOP
4000 BetAmount& = VAL(Response$)
  IF BetAmount& = 0 THEN
  GOTO TheBarMenu
  END IF
  AnsiFile$ = "black2.ans"
  GOSUB ShowAnsi
  Player.Money = (Player.Money - BetAmount&)
  GOSUB ClampStats
  Player.BlackjackHands = Player.BlackjackHands - 1
  RANDOMIZE TIMER
  PlayerCard1% = INT(RND * 11) + 1
  RANDOMIZE TIMER
  DealerCard1% = INT(RND * 11) + 1
  RANDOMIZE TIMER
  PlayerCard2% = INT(RND * 11) + 1
  RANDOMIZE TIMER
  DealerCard2% = INT(RND * 11) + 1
  DispText$ = LTRIM$(STR$(PlayerCard1%))
  DispRow% = 8
  DispCol% = 11
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(DealerCard1%))
  DispRow% = 13
  DispCol% = 11
  GOSUB DisplayMsg
  DispText$ = "||"
  DispRow% = 8
  DispCol% = 19
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(DealerCard2%))
  DispRow% = 13
  DispCol% = 19
  GOSUB DisplayMsg
  PlayerTotal% = (PlayerCard1% + PlayerCard2%)
  DealerTotal% = (DealerCard1% + DealerCard2%)
  IF PlayerTotal% = 22 THEN
  PlayerTotal% = 12
  PlayerCard2% = 1
  END IF
  IF DealerTotal% = 22 THEN
  DealerTotal% = 12
  DealerCard1% = 1
  END IF
  IF ((PlayerTotal% = 21) AND (DealerTotal% = 21)) THEN
  CALL CLRMOL(8, 19, 2, 0)
  DispText$ = LTRIM$(STR$(PlayerCard2%))
  DispRow% = 8
  DispCol% = 19
  DispCodes% = 0
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(PlayerTotal%))
  DispRow% = 11
  DispCol% = 69
  GOSUB DisplayMsg
  DispText$ = "}You both have Blackjack!}  It's a push!"
  DispFg% = 9
  DispRow% = 16
  DispCol% = 8
  DispCodes% = 1
  DispCenter% = 0
  GOSUB DisplayMsg
  Player.Money = (Player.Money + BetAmount&)
  GOSUB ClampStats
  GOSUB PressEnter
  GOTO BlackjackTable
  END IF
  IF ((PlayerTotal% = 21) AND (DealerTotal% < 21)) THEN
  CALL CLRMOL(8, 19, 2, 0)
  DispText$ = LTRIM$(STR$(PlayerCard2%))
  DispRow% = 8
  DispCol% = 19
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(PlayerTotal%))
  DispRow% = 11
  DispCol% = 69
  DispCodes% = 0
  GOSUB DisplayMsg
  DispText$ = "}The Dealer} has Blackjack!"
  DispFg% = 9
  DispRow% = 16
  DispCol% = 8
  DispCodes% = 1
  DispCenter% = 0
  GOSUB DisplayMsg
  GOSUB PressEnter
  CALL CLRMOL(16, 8, 52, 0)
  GOTO BlackjackTable
  END IF
  IF ((PlayerTotal% < 21) AND (DealerTotal% = 21)) THEN
  CALL CLRMOL(8, 19, 2, 0)
  DispText$ = LTRIM$(STR$(PlayerCard2%))
  DispRow% = 8
  DispCol% = 19
  DispCodes% = 0
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(PlayerTotal%))
  DispRow% = 11
  DispCol% = 69
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(DealerTotal%))
  DispRow% = 16
  DispCol% = 69
  GOSUB DisplayMsg
  FmtBuf$ = STR$((BetAmount& * 3))
  GOSUB FormatNumber
  DispText$ = ("}You have Blackjack!}  You win $" + LTRIM$(FmtBuf$))
  DispFg% = 9
  DispRow% = 16
  DispCol% = 8
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  Player.Money = ((BetAmount& * 3) + Player.Money)
  GOSUB ClampStats
  Player.Experience = (Player.Experience + 1000)
  GOTO BlackjackTable
  END IF
4100 PlayerCardCol% = 27
  DO WHILE DealerTotal% <= 21
  DispText$ = LTRIM$(STR$(DealerTotal%))
  DispRow% = 16
  DispCol% = 69
  DispCodes% = 0
  GOSUB DisplayMsg
  DispText$ = "[}H}]it / [}S}]tand"
  DispFg% = 9
  DispRow% = 4
  DispCol% = 57
  DispCodes% = 1
  GOSUB DisplayMsg
  Response$ = ""
  InputRow% = 4
  InputCol% = 72
  DO UNTIL ((UCASE$(Response$) = "H") OR (UCASE$(Response$) = "S"))
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "H" THEN
  RANDOMIZE TIMER
  PlayerDraw% = INT(RND * 10) + 1
  DealerTotal% = DealerTotal% + PlayerDraw%
  DispText$ = LTRIM$(STR$(PlayerDraw%))
  DispFg% = 15
  DispRow% = 13
  DispCol% = PlayerCardCol%
  DispCodes% = 0
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(DealerTotal%))
  DispRow% = 16
  DispCol% = 69
  GOSUB DisplayMsg
  IF DealerTotal% > 21 THEN
  DispText$ = "}Sorry...}You bust!"
  DispFg% = 9
  DispRow% = 16
  DispCol% = 8
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO BlackjackTable
  END IF
  IF DealerTotal% = 21 THEN
  DispText$ = "}You have 21!}  Now let's see what the Dealer does!"
  DispFg% = 9
  DispRow% = 16
  DispCol% = 8
  DispCodes% = 1
  GOSUB DisplayMsg
  CALL DE.LAY(1)
  CALL CLRMOL(16, 8, 52, 0)
  EXIT DO
  END IF
  PlayerCardCol% = PlayerCardCol% + 8
  ELSE
  DispText$ = "}Okay!}  Now let's see what the Dealer does!"
  DispFg% = 9
  DispRow% = 16
  DispCol% = 8
  DispCodes% = 1
  GOSUB DisplayMsg
  CALL DE.LAY(1)
  CALL CLRMOL(16, 8, 52, 0)
  EXIT DO
  END IF
  LOOP
  DealerCardCol% = 27
  CALL CLRMOL(8, 19, 2, 0)
  DispText$ = LTRIM$(STR$(PlayerCard2%))
  DispFg% = 15
  DispRow% = 8
4200 DispCol% = 19
  DispCodes% = 0
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(PlayerTotal%))
  DispRow% = 11
  DispCol% = 69
  GOSUB DisplayMsg
  DO WHILE PlayerTotal% <= 21
  IF PlayerTotal% >= 16 THEN
  DispText$ = "}Dealer} stands!"
  DispFg% = 9
  DispRow% = 16
  DispCol% = 8
  DispCodes% = 1
  GOSUB DisplayMsg
  CALL DE.LAY(1)
  CALL CLRMOL(16, 8, 52, 0)
  EXIT DO
  END IF
  RANDOMIZE TIMER
  DealerDraw% = INT(RND * 10) + 1
  PlayerTotal% = PlayerTotal% + DealerDraw%
  CALL DE.LAY(1)
  DispText$ = LTRIM$(STR$(DealerDraw%))
  DispFg% = 15
  DispRow% = 8
  DispCol% = DealerCardCol%
  DispCodes% = 0
  GOSUB DisplayMsg
  DispText$ = LTRIM$(STR$(PlayerTotal%))
  DispRow% = 11
  DispCol% = 69
  GOSUB DisplayMsg
  CALL DE.LAY(1)
  DealerCardCol% = DealerCardCol% + 8
  LOOP
  IF PlayerTotal% = DealerTotal% THEN
  DispText$ = "}It's a push...}Nobody Wins!"
  DispFg% = 9
  DispRow% = 16
  DispCol% = 8
  DispCodes% = 1
  GOSUB DisplayMsg
  Player.Money = (Player.Money + BetAmount&)
  GOSUB ClampStats
  GOSUB PressEnter
  GOTO BlackjackTable
  END IF
  IF ((PlayerTotal% <= 21) AND (PlayerTotal% > DealerTotal%)) THEN
  DispText$ = "}Sorry...}The Dealer Wins!"
  DispFg% = 9
  DispRow% = 16
  DispCol% = 8
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO BlackjackTable
  END IF
  IF PlayerTotal% < DealerTotal% THEN
  FmtBuf$ = STR$((BetAmount& * 3))
  GOSUB FormatNumber
  DispText$ = ("}Congratulations!}  You Win $" + LTRIM$(FmtBuf$))
  DispFg% = 9
  DispRow% = 16
  DispCol% = 8
  DispCodes% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  Player.Money = ((BetAmount& * 3) + Player.Money)
  GOSUB ClampStats
  Player.Experience = (Player.Experience + 1000)
  GOTO BlackjackTable
  END IF
  IF PlayerTotal% > 21 THEN
  DispText$ = "The }Dealer} busts!"
  DispFg% = 9
  DispRow% = 16
  DispCol% = 8
  DispCodes% = 1
  GOSUB DisplayMsg
  CALL DE.LAY(1)
  CALL CLRMOL(16, 8, 52, 0)
  FmtBuf$ = STR$((BetAmount& * 3))
  GOSUB FormatNumber
  DispText$ = ("}Congratulations...}You win $" + LTRIM$(FmtBuf$))
  DispFg% = 9
  DispRow% = 16
  DispCol% = 8
  DispCodes% = 1
  GOSUB DisplayMsg
  Player.Money = ((BetAmount& * 3) + Player.Money)
  GOSUB ClampStats
  Player.Experience = (Player.Experience + 1000)
  GOSUB PressEnter
  GOTO BlackjackTable
  END IF

' --- Bartender Tips (TIPS.DAT) ---
4300 BartenderTips:
  IF Player.BossSeen = "Y" THEN
  CALL CLRSCRN(0)
  DispText$ = "}Jimmy} doesn't want to talk to you anymore today!"
  DispFg% = 9
  DispRow% = 12
  DispCol% = 0
  DispCodes% = 1
  DispCenter% = 1
  GOSUB DisplayMsg
  GOSUB PressEnter
  GOTO TheBarMenu
  END IF
  RANDOMIZE TIMER
  TipPick% = INT(RND * 16) + 1
  PageIdx% = 0
  FileNum% = FREEFILE
  OPEN "jtalk.dat" FOR INPUT SHARED AS #FileNum%
  DO WHILE PageIdx% < TipPick%
  LINE INPUT #FileNum%, TipLine$
  PageIdx% = PageIdx% + 1
  LOOP
  CLOSE #FileNum%
  AnsiFile$ = "jtalk.ans"
  GOSUB ShowAnsi
  CALL DE.LAY(1)
  DispText$ = (((((("}" + CHR$(34)) + "} ") + RTRIM$(TipLine$)) + " }") + CHR$(34)) + "}")
  DispFg% = 11
  DispRow% = 14
  DispCodes% = 1
  DispCenter% = 1
  GOSUB DisplayMsg
  CALL DE.LAY(1)
  DispText$ = "You thank }Jimmy} and decide to move on..."
  DispFg% = 9
  DispRow% = 16
  GOSUB DisplayMsg
  GOSUB PressEnter
  Player.BossSeen = "Y"
  GOTO TheBarMenu

' --- Restroom Graffiti Wall (WALL.DAT & BADWORDS.LST) ---
4400 RestroomWall:
  DispFg% = 1
  DispRow% = 4
  IF EXISTS(("wall.dat" + CHR$(0))) = 0 THEN
  AnsiFile$ = "wall.ans"
  GOSUB ShowAnsi
  FileNum% = FREEFILE
  OPEN "wall.dat" FOR INPUT LOCK READ WRITE AS #FileNum%
  TempFile% = FREEFILE
  OPEN (("wt" + LTRIM$(STR$(NodeNum%))) + ".dat") FOR OUTPUT LOCK READ WRITE AS #TempFile%
  DO WHILE NOT EOF(FileNum%)
  LINE INPUT #FileNum%, DispText$
  PRINT #TempFile%, DispText$
  LOOP
  CLOSE #FileNum%
  CLOSE #TempFile%
  FileNum% = FREEFILE
  OPEN (("wt" + LTRIM$(STR$(NodeNum%))) + ".dat") FOR INPUT LOCK READ WRITE AS #FileNum%
  DO WHILE NOT EOF(FileNum%)
  LINE INPUT #FileNum%, DispText$
  RANDOMIZE TIMER
  DO WHILE ((WallColor% < 8) OR (WallColor% = DispFg%))
  WallColor% = INT(RND * 15) + 1
  LOOP
  DispFg% = WallColor%
  DispCol% = 7
  DispCodes% = 1
  DispCenter% = 0
  GOSUB DisplayMsg
  DispRow% = DispRow% + 1
  IF (DispRow% > 13 AND NOT EOF(FileNum%)) THEN
  GOSUB PressEnter
  AnsiFile$ = "wall.ans"
  GOSUB ShowAnsi
  DispRow% = 4
  END IF
  LOOP
  DispText$ = "Add your thoughts to the wall? [}Y}/}N}]"
  DispFg% = 9
  DispRow% = 15
  DispCol% = 7
  DispCodes% = 1
  DispCenter% = 0
  GOSUB DisplayMsg
  InputRow% = 15
  InputCol% = 43
  Response$ = ""
  DO UNTIL ((UCASE$(Response$) = "Y") OR (UCASE$(Response$) = "N"))
  GOSUB GetOneKey
  LOOP
  IF UCASE$(Response$) = "Y" THEN
  DispText$ = "                                                                   "
  DispBg% = 1
  DispRow% = 16
  DispCol% = 7
  DispCodes% = 0
  DispCenter% = 0
  GOSUB DisplayMsg
  CALL IN.PUT(67, 0, 11, 1, 0, "", 0, 0, 16, 7, 1)
  ELSE
  CLOSE #FileNum%
  KILL (("wt" + LTRIM$(STR$(NodeNum%))) + ".dat")
  GOTO TheBarMenu
  END IF
  IF UCASE$(Response$) = "" THEN
  CLOSE #FileNum%
  DispBg% = 0
  GOTO TheBarMenu
  ELSE
  WallMsg$ = Response$
  CLOSE #FileNum%
  KILL (("wt" + LTRIM$(STR$(NodeNum%))) + ".dat")
  HasMailFlag$ = "Y"
  IF EXISTS(("badwords.lst" + CHR$(0))) = 0 THEN
  FileNum% = FREEFILE
  OPEN "badwords.lst" FOR INPUT SHARED AS #FileNum%
  DO WHILE NOT EOF(FileNum%)
  INPUT #FileNum%, BadWord$
  IF INSTR(UCASE$(RTRIM$(WallMsg$)), UCASE$(RTRIM$(BadWord$))) > 0 THEN
  HasMailFlag$ = "N"
  EXIT DO
  END IF
  LOOP
  CLOSE #FileNum%
  END IF
  IF HasMailFlag$ = "Y" THEN
  FileNum% = FREEFILE
  OPEN "wall.dat" FOR APPEND LOCK READ WRITE AS #FileNum%
  PRINT #FileNum%, RTRIM$(WallMsg$)
  PRINT #FileNum%, RTRIM$(Player.GangAlias)
  CLOSE #FileNum%
  END IF
  DispBg% = 0
  GOTO TheBarMenu
  END IF
  ELSE
  FileNum% = FREEFILE
  OPEN "wall.dat" FOR APPEND LOCK READ WRITE AS #FileNum%
  DispText$ = "Hey!  Write something on me you punk!"
  PRINT #FileNum%, DispText$
  DispText$ = "Gangland Punk"
  PRINT #FileNum%, DispText$
  CLOSE #FileNum%
  GOTO RestroomWall
  END IF

' --- Sub: Wait for ENTER keypress ---
4500 PressEnter:
  CALL ENTER2(7, 0, 0, "}")
  RETURN

' --- Sub: Format integer/long string FmtBuf$ with thousands commas ---
4600 FormatNumber:
  FmtBuf$ = RTRIM$(LTRIM$(FmtBuf$))
  IF LEN(RTRIM$(LTRIM$(FmtBuf$))) < 9 THEN
4603 FmtBuf$ = (SPACE$((9 - LEN(FmtBuf$))) + FmtBuf$)
  ELSE
4605 FmtBuf$ = LTRIM$(FmtBuf$)
  END IF
4610 FmtBuf$ = ((((LEFT$(FmtBuf$, 3) + ",") + MID$(FmtBuf$, 4, 3)) + ",") + RIGHT$(FmtBuf$, 3))
  IF INSTR(FmtBuf$, " ,") > 0 THEN
4615 FmtBuf$ = RIGHT$(FmtBuf$, 7)
4620 FmtBuf$ = (SPACE$((11 - LEN(FmtBuf$))) + FmtBuf$)
  END IF
  IF INSTR(FmtBuf$, " ,") > 0 THEN
4630 FmtBuf$ = RIGHT$(FmtBuf$, 3)
4640 FmtBuf$ = (SPACE$((11 - LEN(FmtBuf$))) + FmtBuf$)
  END IF
  RETURN

' --- Sub: Display DoorFrame string with trailing newline ---
4700 DisplayMsg:
  CALL DIS.PLAY(DispText$, DispFg%, DispBg%, DispBlink%, 0, DispRow%, DispCol%, 1, DispCenter%, 0, DispCodes%)
  DispBlink% = 0
  RETURN

' --- Sub: Clear screen and send ANSI file (AnsiFile$) ---
ShowAnsi:
  CALL CLRSCRN(0)
  CHDIR "ANSI"
  CALL SENDANSI(AnsiFile$, 0, 1)
  CHDIR ".."
  RETURN

' --- Sub: Display DoorFrame string without trailing newline ---
DisplayMsgNoLF:
  CALL DIS.PLAY(DispText$, DispFg%, DispBg%, DispBlink%, 0, DispRow%, DispCol%, 0, DispCenter%, 0, DispCodes%)
  RETURN

' --- Sub: Read single keypress at (InputRow%, InputCol%) ---
4800 GetOneKey:
  CALL IN.PUT(1, 0, 0, 0, 1, "", 0, 0, InputRow%, InputCol%, 0)
  RETURN

' --- Sub: Read line input into Response$ ---
GetLineInput:
  CALL IN.PUT(InputMaxLen%, 0, InputFg%, 0, 1, "", 0, 0, InputRow%, InputCol%, 1)
  RETURN

' --- Sub: Open PLAYER.DAT shared random-access file ---
4900 OpenPlayerFile:
  FileNum% = FREEFILE
  OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #FileNum% LEN = LEN(Player)
  Player.InUse = "Y"
  RETURN

' --- Sub: Initialize default stats for a new player ---
5000 InitNewPlayer:
  Player.RealName = Name$
  FileNum% = FREEFILE
  IF NewPlayerFlag$ = "N" THEN
  OPEN "umn.dat" FOR INPUT LOCK READ WRITE AS #FileNum%
  INPUT #FileNum%, PageIdx%
  CLOSE #FileNum%
  FileNum% = FREEFILE
  OPEN "umn.dat" FOR OUTPUT LOCK READ WRITE AS #FileNum%
  PRINT #FileNum%, (PageIdx% + 1)
  CLOSE #FileNum%
  Player.MailNum = PageIdx%
  END IF
  Player.LastPlayed = "01-01-1990"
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
  GOSUB OpenPlayerFile
  NumPlayers% = (LOF(FileNum%) \ 154)
  IF NewPlayerFlag$ = "N" THEN
  PUT #FileNum%, (NumPlayers% + 1), Player
  ELSE
  PUT #FileNum%, PlayerRecNum%, Player
  NewPlayerFlag$ = "N"
  END IF
  CLOSE #FileNum%
  GOTO LoadPlayerFile

' --- Save Player, Regenerate SCORES.ANS, and Exit Door ---
5100 SaveAndExit:
  GOSUB OpenPlayerFile
  Player.InUse = "N"
  PUT #FileNum%, PlayerRecNum%, Player
  CLOSE #FileNum%
TYPE ScoreRecType
  GangAlias  AS STRING * 20
  Experience AS LONG
  Level      AS INTEGER
  Pad1       AS STRING * 1
  Dead       AS STRING * 1
END TYPE
DIM ScoreRec AS ScoreRecType
5300 TempFile% = FREEFILE
  OPEN "scores.ans" FOR OUTPUT LOCK READ WRITE AS #FileNum%
  FileNum% = FREEFILE
  OPEN "listpl.dat" FOR INPUT SHARED AS #FileNum%
  DO WHILE NOT EOF(FileNum%)
  LINE INPUT #FileNum%, DispText$
  PRINT #TempFile%, DispText$
  LOOP
  CLOSE #FileNum%
  ScoreRow% = 0
  FileNum% = FREEFILE
  OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #FileNum% LEN = LEN(Player)
  ScoreCount% = (LOF(FileNum%) \ 154)
  ScoreTempFile% = FREEFILE
  OPEN (("temp" + LTRIM$(STR$(NodeNum%))) + ".dat") FOR OUTPUT AS #ScoreTempFile%
  CLOSE #ScoreTempFile%
  ScoreTempFile% = FREEFILE
  OPEN (("temp" + LTRIM$(STR$(NodeNum%))) + ".dat") FOR RANDOM LOCK READ WRITE AS #ScoreTempFile% LEN = LEN(SortRec)
  SortIdx% = 1
  FOR SortIdx% = 1 TO ScoreCount%
  GET #FileNum%, SortIdx%, Player
  ScoreRec.GangAlias = RTRIM$(Player.GangAlias)
  ScoreRec.Experience = Player.Experience
  ScoreRec.Level = Player.Level
  ScoreRec.Dead = Player.Dead
  PUT #ScoreTempFile%, SortIdx%, ScoreRec
  NEXT
  CLOSE #FileNum%
  ScoreCount% = (LOF(ScoreTempFile%) \ 28)
  BestExp& = 1
  SortIdx% = 1
5400 RankIdx% = 1
  FOR RankIdx% = 1 TO ScoreCount%
  DO WHILE SortIdx% <= ScoreCount%
  GET #ScoreTempFile%, SortIdx%, ScoreRec
  IF ((ScoreRec.Experience > BestExp&) AND (ScoreRec.Experience > 0)) THEN
  FmtBuf$ = STR$(ScoreRec.Experience)
  BestAlias$ = ScoreRec.GangAlias
  BestExp& = ScoreRec.Experience
  BestLevel$ = STR$(ScoreRec.Level)
  BestRecNum% = SortIdx%
  END IF
  SortIdx% = SortIdx% + 1
  LOOP
  GET #ScoreTempFile%, BestRecNum%, ScoreRec
  ScoreRec.Experience = 0
  PUT #ScoreTempFile%, BestRecNum%, ScoreRec
  IF ScoreRec.Dead = "Y" THEN
  StatusText$ = "Dead"
  ELSE
  StatusText$ = "Alive"
  END IF
  ScoreAliasCol$ = (" " + RTRIM$(BestAlias$))
  ScoreFmt$ = "\                  \        \             \          \\            \    \"
  ScoreExpCol$ = LTRIM$(FmtBuf$)
  GOSUB FormatNumber
  ScoreExpCol$ = FmtBuf$
  ScoreLvlCol$ = LTRIM$(BestLevel$)
  IF LEN(ScoreLvlCol$) < 2 THEN
  ScoreLvlCol$ = (" " + ScoreLvlCol$)
  END IF
  PRINT #TempFile%, USING ScoreFmt$; ScoreAliasCol$; ScoreExpCol$; ScoreLvlCol$; StatusText$
  ScoreRow% = ScoreRow% + 1
  BestExp& = 1
  SortIdx% = 1
  NEXT
  CLOSE #ScoreTempFile%
  CLOSE #TempFile%
  KILL (("temp" + LTRIM$(STR$(NodeNum%))) + ".dat")
QuitDoor:
  GOSUB SharewareNag

' --- Global ON ERROR Handler (reports ERR / ERL via DoorFrame) ---
5500 ErrHandler:
  CALL CLRSCRN(0)
  CALL DIS.PLAY("@An@ ERROR @has occurred@...Exiting @GANGLAND WARS@", 12, 0, 0, 0, 12, 0, 0, 1, 0, 1)
  CALL DE.LAY(2)
  RESET
  FileNum% = FREEFILE
  OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #FileNum% LEN = LEN(Player)
  IF 30 > 0 THEN
  IF PlayerRecNum% > 0 THEN
  Player.InUse = "N"
  PUT #FileNum%, PlayerRecNum%, Player
  CLOSE #FileNum%
  END IF
  END IF
  PRINT ""
  CALL ERRORS(ERR, ERL)

' --- Unregistered Shareware Nag Banner ---
SharewareNag:
  IF ((RegFlag$ = "N") AND (NagShown% = 0)) THEN
  CALL CLRSCRN(0)
  NagText$ = " %^####^ SUPPORT SHAREWARE %^####^ "
  NagFg% = 15
  NagRow% = 7
  NagCol% = 25
  NagCodes% = 1
  GOSUB DisplayNag
  NagText$ = " HELP YOUR SYSOP REGISTER THIS DOOR "
  NagFg% = 15
  NagBg% = 4
  NagRow% = 9
  NagCenter% = 1
  GOSUB DisplayNag
  NagText$ = "Sunrise Door Software"
  NagFg% = 14
  NagRow% = 11
  NagCenter% = 1
  GOSUB DisplayNag
  NagText$ = "(Voice)  404-256-9518 (9am-9:30pm EST/EDT any day)"
  NagFg% = 11
  NagRow% = 13
  NagCenter% = 1
  GOSUB DisplayNag
  NagText$ = "(EMAIL)  al@sunrisedoors.com"
  NagFg% = 11
  NagRow% = 15
  NagCenter% = 1
  GOSUB DisplayNag
  CALL DE.LAY(7)
  CALL ENTER
  END IF
ExitDoor:
  CALL CLRSCRN(0)
  CALL EXIT.DOOR("Y")
DisplayNag:
  CALL DIS.PLAY(NagText$, NagFg%, NagBg%, NagBlink%, NagBell%, NagRow%, NagCol%, 0, NagCenter%, 0, NagCodes%)
  NagBg% = 0
  NagCenter% = 0
  NagBlink% = 0
  NagBell% = 0
  NagCodes% = 0
  RETURN

' --- Sub: Clamp negative Player.Money and Player.GangMembers to 0 ---
ClampStats:
  IF Player.Money < 0 THEN Player.Money = 0
  IF Player.GangMembers < 0 THEN Player.GangMembers = 0
  RETURN
