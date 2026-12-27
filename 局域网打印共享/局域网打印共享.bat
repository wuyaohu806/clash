@echo off
chcp 936 >nul
color 0F
setlocal enabledelayedexpansion

set "VER=3.5"
set "LOG=%USERPROFILE%\Desktop\SMB_%COMPUTERNAME%.log"
set "ERR_COUNT=0"

call :check_admin
set "ADMIN_STATUS=%errorlevel%"
call :log ===== 会话开始 =====

if "%1"=="1" goto c1
if "%1"=="3" goto c3
if "%1"=="4" goto c4
if "%1"=="5" goto c5
if "%1"=="7" goto c7
if "%1"=="9" goto c9
goto menu

:check_admin
net session >nul 2>&1
exit /b %errorlevel%

:elevate
powershell -Command "Start-Process cmd '/c %~f0 %1' -Verb RunAs"
exit /b

:log
>>"%LOG%" echo [%DATE% %TIME%] %*
exit /b

:log_error
set /a ERR_COUNT+=1
>>"%LOG%" echo [%DATE% %TIME%] [ERROR] %*
exit /b

:get_ip
set "ip="
for /f "tokens=4" %%i in ('route print -4 ^| findstr /b "0.0.0.0"') do set "ip=%%i" & goto :gip
for /f "tokens=2 delims=:" %%i in ('ipconfig ^| findstr /i "IPv4" ^| findstr /v "127."') do set "ip=%%i" & goto :gip
:gip
set "ip=%ip: =%"
exit /b

:reg_write
reg add %1 /v %2 /t %3 /d %4 /f >nul
if errorlevel 1 (echo   [!] %1\%2 & call :log_error %1\%2) else (echo   [v] %1\%2  =  %4 & call :log %1\%2 = %4)
exit /b 0



:list_shares
set "SHR_COUNT=0"
for /f "skip=2 tokens=2 delims=," %%a in ('wmic share where "type=0" get name /format:csv 2^>nul') do (
    set "s=%%a"
    if not "!s!"=="" (
        if "!s:$=!"=="!s!" (
            set /a SHR_COUNT+=1
            set "SHR_!SHR_COUNT!=!s!"
        )
    )
)
exit /b 0

:list_printers
set "PRN_COUNT=0"
for /f "tokens=2 delims==" %%a in ('wmic printer get name /format:value 2^>nul') do (
    if not "%%a"=="" (set /a PRN_COUNT+=1 & set "PRN_!PRN_COUNT!=%%a")
)
exit /b 0

:refresh_smb
net stop server /y >nul 2>&1
net start server >nul 2>&1
echo   [v] SMB 服务已刷新
exit /b 0


:enable_guest
call :reg_write "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters" "EnableGuestAccess" REG_DWORD 1
call :reg_write "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" "LimitBlankPasswordUse" REG_DWORD 0
call :reg_write "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" "restrictanonymous" REG_DWORD 0
call :reg_write "HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" "AllowInsecureGuestAuth" REG_DWORD 1
net user Guest /active:yes >nul 2>&1
call :reg_write "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" "ForceGuest" REG_DWORD 1
secedit /export /cfg "%TEMP%\sec.cfg" >nul 2>&1
powershell -NoProfile -Command "$c=Get-Content '%TEMP%\sec.cfg'; $c=$c -replace 'SeDenyNetworkLogonRight\s*=.*','SeDenyNetworkLogonRight ='; $c=$c -replace 'SeNetworkLogonRight\s*=.*','SeNetworkLogonRight = *S-1-1-0,*S-1-5-32-546,*S-1-5-32-544,*S-1-5-11'; Set-Content '%TEMP%\sec.cfg' $c" >nul 2>&1
secedit /configure /db "%TEMP%\sec.sdb" /cfg "%TEMP%\sec.cfg" /areas USER_RIGHTS >nul 2>&1
exit /b 0

:menu
cls
echo  +----------------------------------------+
echo  ^|          SMB 网络共享管理器 v%VER%         ^|
echo  +----------------------------------------+
echo.
if "%ADMIN_STATUS%"=="0" (echo   [管理员]) else (echo   [普通用户])
echo.
echo   1.  新建 SMB 共享
echo   2.  查看共享列表
echo   3.  停止非系统共享
echo   4.  删除指定共享
echo   5.  SMB 安全设置
echo   6.  查看操作日志
echo   7.  删除所有共享
echo   8.  导出日志
echo   9.  打印机共享
echo   0.  退出
echo.
echo  +----------------------------------------+
set "c="
set /p c=  请选择 (0-9):
if "%c%"=="1" goto c1
if "%c%"=="2" goto c2
if "%c%"=="3" goto c3
if "%c%"=="4" goto c4
if "%c%"=="5" goto c5
if "%c%"=="6" goto c6
if "%c%"=="7" goto c7
if "%c%"=="8" goto c8
if "%c%"=="9" goto c9
if "%c%"=="0" goto exit_clean
goto menu


:c1
call :check_admin
if %errorlevel% neq 0 call :elevate 1 & exit /b
cls
echo  +----------------------------------------+
echo  ^|            新建 SMB 共享                ^|
echo  +----------------------------------------+
echo.
set "fp="
for /f "delims=" %%a in ('powershell -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; $d=New-Object System.Windows.Forms.FolderBrowserDialog; if($d.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK){Write-Host $d.SelectedPath}"') do set "fp=%%a"
if "%fp%"=="" echo   [取消] & pause & goto menu
echo   路径: %fp%
if "%fp:~-1%"=="\" set "fp=%fp:~0,-1%"
for %%f in ("%fp%") do set "sn=%%~nxf"
if "%sn%"=="" for /f "tokens=1 delims=:" %%d in ("%fp%") do set "sn=%%d"
echo   共享名: %sn% （回车确认）
set "sn_input="
set /p sn_input=  修改共享名（直接回车用上面名称）:
if not "%sn_input%"=="" set "sn=%sn_input%"
if "%sn%"=="" echo   [取消] & pause & goto menu
net share "%sn%" /delete >nul 2>&1
call :get_ip
net share "%sn%"="%fp%" /GRANT:Everyone,FULL /unlimited
icacls "%fp%" /grant Everyone:(OI)(CI)F /T /Q >nul 2>&1
call :enable_guest
if errorlevel 1 (echo   [x] 创建失败 & call :log_error 共享创建失败: %sn%) else (echo   [v] 创建成功 & echo   Windows: \\%ip%\%sn% & echo   macOS:   smb://%ip%/%sn% & call :log 共享创建成功: %sn% = %fp%)
echo.
pause
goto menu


:c2
cls
echo  +----------------------------------------+
echo  ^|              共享列表                   ^|
echo  +----------------------------------------+
echo.
call :list_shares
if "%SHR_COUNT%"=="0" echo   [无共享] & pause & goto menu
set "i=1"
:s2_loop
if %i% gtr %SHR_COUNT% goto s2_end
echo   !SHR_%i%!
set /a i+=1
goto s2_loop
:s2_end
echo.
pause
goto menu


:c3
call :check_admin
if %errorlevel% neq 0 call :elevate 3 & exit /b
cls
echo  +----------------------------------------+
echo  ^|          停止非系统共享                ^|
echo  +----------------------------------------+
echo.
set "yn="
set /p yn=  确认删除所有非系统共享? (Y/N):
if /i not "%yn%"=="Y" goto menu
call :list_shares
set "i=1"
:s3_loop
if %i% gtr %SHR_COUNT% goto s3_end
set "sname=!SHR_%i%!"
echo !sname! | findstr /l "$" >nul || (
    net share "!sname!" /delete >nul 2>&1
    if errorlevel 1 (echo   [x] !sname!) else (echo   [v] !sname!)
)
set /a i+=1
goto s3_loop
:s3_end
call :refresh_smb
echo.
pause
goto menu


:c4
call :check_admin
if %errorlevel% neq 0 call :elevate 4 & exit /b
cls
echo  +----------------------------------------+
echo  ^|           删除指定共享                  ^|
echo  +----------------------------------------+
echo.
call :list_shares
if "%SHR_COUNT%"=="0" echo   [无共享] & pause & goto menu
set "i=1"
:s4_list
if %i% gtr %SHR_COUNT% goto s4_ask
echo   %i%.  !SHR_%i%!
set /a i+=1
goto s4_list
:s4_ask
echo.
set "num="
set /p num=  序号 (回车取消):
if not defined num goto menu
set /a "num=num" 2>nul || goto menu
if %num% lss 1 goto menu
if %num% gtr %SHR_COUNT% goto menu
set "sname=!SHR_%num%!"
if not defined sname goto menu
echo.
echo   选中: %sname%
echo %sname% | findstr /l "$" >nul && echo   [注意] 系统共享
set "yn="
set /p yn=  确认删除? (Y/N):
if /i not "%yn%"=="Y" goto menu
echo.
net share "%sname%" /delete
if errorlevel 1 (
    echo   [x] 删除失败
    call :log_error 删除失败: %sname%
) else (
    echo   [v] 已删除
    call :log 已删除: %sname%
    call :refresh_smb
)
echo.
pause
goto menu


:c5
call :check_admin
if %errorlevel% neq 0 call :elevate 5 & exit /b
cls
echo  +----------------------------------------+
echo  ^|            SMB 安全设置                ^|
echo  +----------------------------------------+
echo.
echo   1.  启用来宾访问 (Guest)
echo   2.  关闭来宾访问
echo   3.  启用 SMB 1.0
echo   4.  关闭 SMB 1.0
echo   5.  开放端口 445
echo   0.  返回
echo.
set "sc="
set /p sc=  请选择 (1-5/0):
if "%sc%"=="0" goto menu
if "%sc%"=="1" goto c5a
if "%sc%"=="2" goto c5b
if "%sc%"=="3" goto c5c
if "%sc%"=="4" goto c5d
if "%sc%"=="5" goto c5e
goto c5

:c5a
echo.
echo   [警告] 来宾访问无需密码
set "yn="
set /p yn=  确认继续? (Y/N):
if /i not "%yn%"=="Y" goto c5
call :enable_guest
echo   [v] Guest 已启用，免密码共享已开启
call :refresh_smb
echo.
pause
goto c5

:c5b
call :reg_write "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters" "EnableGuestAccess" REG_DWORD 0
call :reg_write "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" "LimitBlankPasswordUse" REG_DWORD 1
echo.
pause
goto c5

:c5c
echo.
echo   [警告] SMB 1.0 有安全漏洞
set "yn="
set /p yn=  确认启用? (Y/N):
if /i not "%yn%"=="Y" goto c5
call :reg_write "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters" "SMB1" REG_DWORD 1
powershell -NoProfile -Command "Enable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol -All" >nul 2>&1
echo.
pause
goto c5

:c5d
call :reg_write "HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters" "SMB1" REG_DWORD 0
powershell -NoProfile -Command "Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol" >nul 2>&1
echo.
pause
goto c5

:c5e
netsh advfirewall firewall delete rule name="SMB-TCP-445" >nul 2>&1
netsh advfirewall firewall add rule name="SMB-TCP-445" dir=in action=allow protocol=TCP localport=445 profile=any >nul 2>&1
echo   [v] 端口 445 已开放
echo.
pause
goto c5


:c6
cls
echo  +----------------------------------------+
echo  ^|              操作日志                   ^|
echo  +----------------------------------------+
echo.
if exist "%LOG%" (type "%LOG%") else (echo   暂无操作日志)
echo.
pause
goto menu


:c7
call :check_admin
if %errorlevel% neq 0 call :elevate 7 & exit /b
cls
echo  +----------------------------------------+
echo  ^|           删除所有共享                  ^|
echo  +----------------------------------------+
echo   [注意] 系统共享不会被删除
echo.
net share
echo.
set "yn="
set /p yn=  确认? (Y/N):
if /i not "%yn%"=="Y" goto menu
call :list_shares
set "i=1"
:s7_loop
if %i% gtr %SHR_COUNT% goto s7_end
set "sname=!SHR_%i%!"
echo !sname! | findstr /l "$" >nul || (
    net share "!sname!" /delete >nul 2>&1
    if errorlevel 1 (echo   [x] !sname!) else (echo   [v] !sname!)
)
set /a i+=1
goto s7_loop
:s7_end
echo.
pause
goto menu


:c8
cls
echo  +----------------------------------------+
echo  ^|              导出日志                   ^|
echo  +----------------------------------------+
echo.
if not exist "%LOG%" (echo   [!] 无日志 & pause & goto menu)
set "np="
set /p np=  目标路径 (回车取消):
if "%np%"=="" goto menu
copy "%LOG%" "%np%" >nul 2>&1
if errorlevel 1 (echo   [x] 导出失败) else (echo   [v] 已复制)
echo.
pause
goto menu


:c9
call :check_admin
if %errorlevel% neq 0 call :elevate 9 & exit /b
:pmenu
cls
echo  +----------------------------------------+
echo  ^|            打印机共享                   ^|
echo  +----------------------------------------+
echo.
echo   1.  列出打印机
echo   2.  共享打印机
echo   3.  取消共享
echo   4.  查看已共享
echo   5.  修复打印服务
echo   0.  返回
echo.
set "sp="
set /p sp=  请选择 (1-5/0):
if "%sp%"=="0" goto menu
if "%sp%"=="1" goto plist
if "%sp%"=="2" goto pshare
if "%sp%"=="3" goto punshare
if "%sp%"=="4" goto pview
if "%sp%"=="5" goto pfix
goto pmenu

:plist
cls
echo  +----------------------------------------+
echo  ^|            打印机列表                   ^|
echo  +----------------------------------------+
echo.
call :list_printers
if "%PRN_COUNT%"=="0" (echo   无打印机) else (for /l %%n in (1,1,%PRN_COUNT%) do echo   %%n. !PRN_%%n!)
echo.
pause
goto pmenu

:pshare
cls
echo  +----------------------------------------+
echo  ^|            共享打印机                   ^|
echo  +----------------------------------------+
echo.
call :list_printers
if "%PRN_COUNT%"=="0" (echo   [!] 无打印机 & pause & goto pmenu)
for /l %%n in (1,1,%PRN_COUNT%) do echo   %%n. !PRN_%%n!
echo.
set "pn="
set /p pn=  序号 (回车取消):
if "%pn%"=="" goto pmenu
set "pn=%pn: =%"
if not "%pn%" geq "1" goto pshare
if not "%pn%" leq "%PRN_COUNT%" goto pshare
set "pname="
for /l %%n in (1,1,%PRN_COUNT%) do if "%%n"=="%pn%" set "pname=!PRN_%%n!"
if "%pname%"=="" goto pshare
echo   共享: %pname%
cscript /nologo "%windir%\System32\Printing_Admin_Scripts\zh-CN\prncnfg.vbs" -t -p "%pname%" -h "%pname%" +shared
echo.
pause
goto pmenu

:punshare
cls
echo  +----------------------------------------+
echo  ^|            取消共享                     ^|
echo  +----------------------------------------+
echo.
call :list_printers
if "%PRN_COUNT%"=="0" (echo   [!] 无打印机 & pause & goto pmenu)
for /l %%n in (1,1,%PRN_COUNT%) do echo   %%n. !PRN_%%n!
echo.
set "pn="
set /p pn=  序号 (回车取消):
if "%pn%"=="" goto pmenu
set "pn=%pn: =%"
if not "%pn%" geq "1" goto punshare
if not "%pn%" leq "%PRN_COUNT%" goto punshare
set "pname="
for /l %%n in (1,1,%PRN_COUNT%) do if "%%n"=="%pn%" set "pname=!PRN_%%n!"
if "%pname%"=="" goto punshare
echo   取消: %pname%
cscript /nologo "%windir%\System32\Printing_Admin_Scripts\zh-CN\prncnfg.vbs" -t -p "%pname%" -shared
echo.
pause
goto pmenu

:pview
cls
echo  +----------------------------------------+
echo  ^|          已共享的打印机                  ^|
echo  +----------------------------------------+
echo.
wmic printer where "shared=TRUE" get name,sharename /format:table 2>nul
echo.
pause
goto pmenu

:pfix
cls
echo  +----------------------------------------+
echo  ^|          修复打印服务                   ^|
echo  +----------------------------------------+
echo.
net stop spooler /y >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Print" /v RpcAuthnLevelPrivacyEnabled /t REG_DWORD /d 0 /f >nul 2>&1
net start spooler >nul 2>&1
echo   [v] 打印服务已修复
echo.
pause
goto pmenu


:exit_clean
call :log ===== 会话结束 =====
exit /b