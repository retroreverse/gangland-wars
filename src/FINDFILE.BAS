' ============================================================================
' FINDFILE.BAS - DOS INT 21h FindFirst / FindNext Helpers (QuickBASIC 4.5)
'
' Wraps DOS INT 21h functions 2Fh (Get DTA), 1Ah (Set DTA), 4Eh (Find First),
' and 4Fh (Find Next) via QB.LIB INTERRUPTX.
'
' Compiler: Microsoft QuickBASIC 4.5 (BC /O /C:512)
' ============================================================================

TYPE RegTypeX
  ax    AS INTEGER
  bx    AS INTEGER
  cx    AS INTEGER
  dx    AS INTEGER
  bp    AS INTEGER
  si    AS INTEGER
  di    AS INTEGER
  flags AS INTEGER
  ds    AS INTEGER
  es    AS INTEGER
END TYPE

DECLARE SUB INTERRUPTX (IntNum AS INTEGER, InReg AS RegTypeX, OutReg AS RegTypeX)

' FindFirst: searches for first file matching FileSpec$ (attributes &H37).
SUB FindFirst (FileSpec$, Dta$, ErrCode%)
  DIM Regs AS RegTypeX
  FileSpec$ = FileSpec$ + CHR$(0)
  Regs.ax = &H2F00
  CALL INTERRUPTX(&H21, Regs, Regs)
  OldSeg% = es   ' (sic) original reads unassigned SINGLE local instead of Regs.es
  OldOff% = bx   ' (sic) original reads unassigned SINGLE local instead of Regs.bx
  Dta$ = SPACE$(43)
  Regs.ax = &H1A00
  Regs.dx = SADD(Dta$)
  Regs.ds = VARSEG(Dta$)
  CALL INTERRUPTX(&H21, Regs, Regs)
  Regs.ax = &H4E00
  Regs.cx = &H37
  Regs.dx = SADD(FileSpec$)
  Regs.ds = VARSEG(FileSpec$)
  CALL INTERRUPTX(&H21, Regs, Regs)
  ErrCode% = Regs.ax
  Regs.ax = &H1A00
  Regs.ds = OldSeg%
  Regs.dx = OldOff%
  CALL INTERRUPTX(&H21, Regs, Regs)
  FileSpec$ = LEFT$(FileSpec$, LEN(FileSpec$) - 1)
END SUB

' FindNext: continues a search started by FindFirst using the same DTA buffer.
SUB FindNext (FileSpec$, Dta$, ErrCode%)
  DIM Regs AS RegTypeX
  FileSpec$ = FileSpec$ + CHR$(0)
  Regs.ax = &H2F00
  CALL INTERRUPTX(&H21, Regs, Regs)
  OldSeg% = es   ' (sic) original reads unassigned SINGLE local instead of Regs.es
  OldOff% = bx   ' (sic) original reads unassigned SINGLE local instead of Regs.bx
  Regs.ax = &H1A00
  Regs.dx = SADD(Dta$)
  Regs.ds = VARSEG(Dta$)
  CALL INTERRUPTX(&H21, Regs, Regs)
  Regs.ax = &H4F00
  CALL INTERRUPTX(&H21, Regs, Regs)
  ErrCode% = Regs.ax
  Regs.ax = &H1A00
  Regs.ds = OldSeg%
  Regs.dx = OldOff%
  CALL INTERRUPTX(&H21, Regs, Regs)
  FileSpec$ = LEFT$(FileSpec$, LEN(FileSpec$) - 1)
END SUB
