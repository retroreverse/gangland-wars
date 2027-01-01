' ============================================================================
' FILEEXIS.BAS - DOS File Existence Helper (QuickBASIC 4.5)
'
' Provides FileExist%(FileSpec$), which allocates a 43-byte DOS DTA buffer and
' invokes FindFirst to return -1 if a matching file exists or 0 otherwise.
'
' Compiler: Microsoft QuickBASIC 4.5 (BC /O /C:512)
' ============================================================================

DECLARE SUB FindFirst (FileSpec$, Dta$, ErrCode%)

FUNCTION FileExist% (FileSpec$)
  Dta$ = SPACE$(43)
  CALL FindFirst(FileSpec$, Dta$, ErrCode%)
  IF ErrCode% = 0 THEN
    FileExist% = -1
  ELSE
    FileExist% = 0
  END IF
END FUNCTION
