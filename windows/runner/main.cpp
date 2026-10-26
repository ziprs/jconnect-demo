#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include <cwchar>

#include "flutter_window.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  // Satu instans saja: klik ikon lagi cukup memunculkan jendela yang sudah ada.
  HANDLE single_instance =
      ::CreateMutexW(nullptr, TRUE, L"JConnectDemo.SingleInstance");
  if (single_instance && ::GetLastError() == ERROR_ALREADY_EXISTS) {
    if (HWND existing = ::FindWindowW(L"FLUTTER_RUNNER_WIN32_WINDOW", L"JConnect Demo")) {
      ::ShowWindow(existing, SW_RESTORE);
      ::SetForegroundWindow(existing);
    }
    return EXIT_SUCCESS;
  }

  // Layar tidak meredup/tidur selama demo berjalan di stage.
  ::SetThreadExecutionState(ES_CONTINUOUS | ES_DISPLAY_REQUIRED |
                            ES_SYSTEM_REQUIRED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(480, 960);
  if (!window.Create(L"JConnect Demo", origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  // Default layar penuh tanpa bingkai (mode kios). Keluar: Alt+F4 atau
  // Panel Petugas > Tutup Aplikasi. Jalankan dengan --windowed untuk jendela biasa.
  if (wcsstr(command_line, L"--windowed") == nullptr) {
    HWND hwnd = window.GetHandle();
    MONITORINFO monitor_info = {sizeof(monitor_info)};
    // Monitor tempat kursor/sentuhan terakhir (mis. monitor sentuh yang
    // dipakai membuka ikon), bukan selalu monitor utama.
    POINT cursor = {0, 0};
    ::GetCursorPos(&cursor);
    ::GetMonitorInfo(::MonitorFromPoint(cursor, MONITOR_DEFAULTTOPRIMARY),
                     &monitor_info);
    const RECT& r = monitor_info.rcMonitor;
    ::SetWindowLongPtr(hwnd, GWL_STYLE, WS_POPUP | WS_CLIPCHILDREN);
    ::SetWindowPos(hwnd, HWND_TOP, r.left, r.top, r.right - r.left,
                   r.bottom - r.top, SWP_FRAMECHANGED | SWP_NOACTIVATE);
  }

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  if (single_instance) {
    ::ReleaseMutex(single_instance);
    ::CloseHandle(single_instance);
  }
  return EXIT_SUCCESS;
}
