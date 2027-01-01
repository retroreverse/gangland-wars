' ============================================================================
' GWRESET.BAS - Gangland Wars v3.7 Game Reset Utility
'
' Resets a Gangland Wars game directory by truncating and deleting PLAYER.DAT
' and WALL.DAT, resetting UMN.DAT (next user message number) to 1, clearing
' all files in the MAIL subdirectory, and printing a confirmation message.
'
' Compiler: Microsoft QuickBASIC 4.5 (BC /O /V /C:512)
' Linker:   Microsoft Overlay Linker 3.69 (LINK /EXEPACK /NOE ... BCOM45.LIB)
' ============================================================================

CLS
OPEN "player.dat" FOR OUTPUT AS #1
CLOSE #1
KILL "player.dat"
OPEN "wall.dat" FOR OUTPUT AS #1
CLOSE #1
KILL "wall.dat"
OPEN "umn.dat" FOR OUTPUT AS #1
PRINT #1, 1
CLOSE #1
CHDIR "MAIL"
OPEN "m.dat" FOR OUTPUT AS #1
CLOSE #1
KILL "*.*"
CHDIR ".."
PRINT "GANGLAND WARS has been RESET"
END
