rmdir linux\units /s /q

SET DERLEYICI_YOL=C:\lazarus\fpc\3.0.4\bin\x86_64-win64
%DERLEYICI_YOL%\make.exe OS_TARGET=linux CPU_TARGET=i386 FPCOPT="-Fu..\elera"

@pause