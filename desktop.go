package main

import (
	"os"
	"path/filepath"
	"strconv"
	"syscall"
	"time"
	"unsafe"
)

var u = syscall.NewLazyDLL("user32.dll")
var k = syscall.NewLazyDLL("kernel32.dll")

//go:uintptrescapes
func call(name string, args ...uintptr) uintptr { v, _, _ := u.NewProc(name).Call(args...); return v }
func str(s string) uintptr {
	if v, ok := keys[s]; ok {
		return v
	}
	panic(s)
}

var keep = []*uint16{syscall.StringToUTF16Ptr("Progman"), syscall.StringToUTF16Ptr("WorkerW"), syscall.StringToUTF16Ptr("SHELLDLL_DefView")}
var keys = map[string]uintptr{"Progman": uintptr(unsafe.Pointer(keep[0])), "WorkerW": uintptr(unsafe.Pointer(keep[1])), "SHELLDLL_DefView": uintptr(unsafe.Pointer(keep[2]))}

func pid(h uintptr) int {
	var n uint32
	call("GetWindowThreadProcessId", h, uintptr(unsafe.Pointer(&n)))
	return int(n)
}
func main() {
	if len(os.Args) != 4 {
		return
	}
	id, _ := strconv.Atoi(os.Args[1])
	parent, _ := strconv.Atoi(os.Args[2])
	file := filepath.Join(os.Args[3], "pause")
	if id < 1 || parent < 1 {
		return
	}
	os.Remove(file)
	defer os.Remove(file)
	ph, _, _ := k.NewProc("OpenProcess").Call(0x100000, 0, uintptr(parent))
	if ph == 0 {
		return
	}
	call("SetProcessDPIAware")
	var app, worker uintptr
	cb := syscall.NewCallback(func(h, l uintptr) uintptr {
		if pid(h) == id && call("IsWindowVisible", h) != 0 && call("GetWindow", h, 4) == 0 {
			app = h
		}
		return 1
	})
	for i := 0; i < 100 && app == 0; i++ {
		time.Sleep(150 * time.Millisecond)
		call("EnumWindows", cb, 0)
	}
	if app == 0 {
		return
	}
	time.Sleep(650 * time.Millisecond)
	prog := call("FindWindowW", str("Progman"), 0)
	if prog == 0 {
		return
	}
	call("SendMessageTimeoutW", prog, 0x052c, 0xd, 1, 2, 1000, 0)
	call("EnumWindows", syscall.NewCallback(func(h, l uintptr) uintptr {
		if call("FindWindowExW", h, 0, str("SHELLDLL_DefView"), 0) != 0 {
			worker = call("FindWindowExW", 0, h, str("WorkerW"), 0)
			if worker != 0 {
				return 0
			}
		}
		return 1
	}), 0)
	if worker == 0 {
		worker = call("FindWindowExW", prog, 0, str("WorkerW"), 0)
	}
	if worker == 0 || pid(worker) != pid(prog) || pid(app) != id {
		return
	}
	w, h := call("GetSystemMetrics", 0), call("GetSystemMetrics", 1)
	idx := ^uintptr(15)
	style := call("GetWindowLongW", app, idx)
	call("SetWindowLongW", app, idx, (style&^0x80cf0000)|0x40000000)
	call("SetParent", app, worker)
	if call("GetParent", app) != worker {
		return
	}
	call("SetWindowPos", app, 1, 0, 0, w, h, 0x70)
	paused := false
	for pid(app) == id {
		status, _, _ := k.NewProc("WaitForSingleObject").Call(ph, 900)
		if status != 258 || call("IsWindow", worker) == 0 {
			call("PostMessageW", app, 16, 0, 0)
			return
		}
		f := call("GetForegroundWindow")
		var r [4]int32
		call("GetWindowRect", f, uintptr(unsafe.Pointer(&r[0])))
		p := pid(f)
		full := p != parent && p != id && p != pid(prog) && r[0] <= 0 && r[1] <= 0 && int(r[2]) >= int(w) && int(r[3]) >= int(h)
		if full != paused {
			if full {
				os.WriteFile(file, nil, 0600)
			} else {
				os.Remove(file)
			}
			paused = full
		}
	}
}
