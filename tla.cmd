@echo off & setlocal & set "J=java" & set "JAR=%~dp0.tools\tla2tools.jar" & (if defined TLA_JAVA set "J=%TLA_JAVA%") & (if defined TLA_JAR set "JAR=%TLA_JAR%")
rem SPDX-License-Identifier: MIT
"%J%" -Dtla.root="%~dp0." -cp "%JAR%" "%~dp0scripts\Tla.java" %*
