rmdir linux\units /s /q

SET DERLEYICI_YOL=C:\lazarus\fpc\3.0.4\bin\i386-win32
%DERLEYICI_YOL%\make.exe OS_TARGET=linux CPU_TARGET=i386 FPCOPT="-Fu..\elera"

@pause