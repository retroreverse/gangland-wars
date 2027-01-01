' ============================================================================
' GWMAINT.BAS - Gangland Wars v3.7 Nightly Maintenance Utility
'
' Removes players inactive for 14+ days (or marks them DELETED when AIP
' players are active so record indices remain stable), deletes their mail
' files, resurrects dead players, increments inactivity counters for active
' players, and replaces PLAYER.DAT with the compacted PLAYER2.DAT.
'
' Compiler: Microsoft QuickBASIC 4.5 (BC /O /V /X /C:512)
' Linker:   Microsoft Overlay Linker 3.69 (LINK /EXEPACK /NOE ... BCOM45.LIB)
' ============================================================================

CLS
ON ERROR GOTO ErrHandler

LOCATE 1, 5
COLOR 9, 0
PRINT "-";
COLOR 11
PRINT " GANGLAND WARS";
COLOR 9
PRINT " MAINTENANCE PROGRAM -"

TYPE PlayerRec
  RealName AS STRING * 30
  GangAlias AS STRING * 20
  MailNum AS INTEGER
  Pad1 AS STRING * 95
  Dead AS STRING * 1
  Pad2 AS STRING * 3
  IsAip AS STRING * 1
  DaysInactive AS INTEGER
END TYPE

DIM Player AS PlayerRec

LOCATE 3, 7
COLOR 11
PRINT "Deleting ";
COLOR 9
PRINT "Inactive Players & ";
COLOR 11
PRINT "Resurrecting ";
COLOR 9
PRINT "Players"
SLEEP 1

AipActive$ = "N"
f1 = FREEFILE
OPEN "player.dat" FOR RANDOM LOCK READ WRITE AS #f1 LEN = LEN(Player)
TotalPlayers% = LOF(f1) \ LEN(Player)

RecIdx% = 1
FOR RecIdx% = 1 TO TotalPlayers%
  GET #f1, RecIdx%, Player
  IF Player.IsAip = "Y" THEN
    AipActive$ = "Y"
    EXIT FOR
  END IF
NEXT RecIdx%

RecIdx% = 1
OutIdx% = 1
f2 = FREEFILE
OPEN "player2.dat" FOR RANDOM LOCK READ WRITE AS #f2 LEN = LEN(Player)

FOR RecIdx% = 1 TO TotalPlayers%
  GET #f1, RecIdx%, Player
  IF Player.DaysInactive >= 14 THEN
    CHDIR "MAIL"
    f3 = FREEFILE
    OPEN "m" + LTRIM$(STR$(Player.MailNum)) + ".dat" FOR OUTPUT LOCK READ WRITE AS #f3
    CLOSE #f3
    KILL "m" + LTRIM$(STR$(Player.MailNum)) + ".dat"
    CHDIR ".."
    IF AipActive$ = "Y" THEN
      Player.RealName = "DELETED"
      Player.GangAlias = "DELETED"
      Player.Dead = "N"
      PUT #f2, OutIdx%, Player
      OutIdx% = OutIdx% + 1
    END IF
  ELSE
    Player.DaysInactive = Player.DaysInactive + 1
    Player.Dead = "N"
    PUT #f2, OutIdx%, Player
    OutIdx% = OutIdx% + 1
  END IF
NEXT RecIdx%

CLOSE #f2
CLOSE #f1
KILL "player.dat"
NAME "player2.dat" AS "player.dat"

LOCATE 5, 5
COLOR 9, 0
PRINT "-";
COLOR 11
PRINT " MAINTENANCE ";
COLOR 9
PRINT "COMPLETE FOR ";
COLOR 11
PRINT DATE$ + " ";
COLOR 9
PRINT "-"
COLOR 7, 0
END

ErrHandler:
IF ERR = 70 THEN
  RESUME
END IF
PRINT ""
COLOR 12, 0
PRINT "ERROR in GWMAINT....Exiting Program..."
PRINT ""
PRINT "Error:"; STR$(ERR); "  ..  Line #:"; STR$(ERL)
COLOR 7, 0
END
