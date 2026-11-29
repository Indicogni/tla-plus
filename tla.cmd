@echo off & setlocal & set "J=java" & (if defined TLA_JAVA set "J=%TLA_JAVA%")
rem SPDX-License-Identifier: MIT
"%J%" -Dtla.root="%~dp0." "%~dp0scripts\Tla.java" %*
