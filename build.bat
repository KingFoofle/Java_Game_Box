@echo off
setlocal

echo Building Java Game Box...

:: Check for javac
where javac >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] javac not found in PATH.
    if defined JAVA_HOME (
        echo Checking JAVA_HOME...
        if exist "%JAVA_HOME%\bin\javac.exe" (
             echo Found javac in JAVA_HOME.
             set "PATH=%JAVA_HOME%\bin;%PATH%"
             goto :CHECK_JAR
        )
    )
    echo Please install JDK and ensure javac is in your PATH.
    pause
    exit /b 1
)

:CHECK_JAR
:: Check for jar
where jar >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] jar command not found in PATH.
    pause
    exit /b 1
)

:: Create build directory
if exist build rmdir /s /q build
mkdir build

:: Compile Java sources
echo Compiling sources...
dir /s /B "src\*.java" > sources.txt
javac -d build @sources.txt
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Compilation failed.
    del sources.txt
    pause
    exit /b 1
)
del sources.txt

:: Copy resources
echo Copying resources...
xcopy "res" "build" /s /e /y /q

:: Create Manifest
echo Main-Class: Main.Launch> Manifest.txt

:: Package Jar
echo Packaging Jar...
jar cvfm JavaGameBox.jar Manifest.txt -C build .
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Packaging failed.
    del Manifest.txt
    pause
    exit /b 1
)

:: Cleanup
del Manifest.txt
rmdir /s /q build

echo ---------------------------------------
echo Build complete! JavaGameBox.jar created.
echo You can run it with: java -jar JavaGameBox.jar
echo ---------------------------------------
pause
endlocal
