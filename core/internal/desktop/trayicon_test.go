package desktop

import (
	"bytes"
	"image/png"
	"testing"
)

// Every tray state has its icon in both formats: a PNG with a transparent
// corner, the window's white frame, and the sun in the state's color, and an
// ICO.
func TestTrayIcons(t *testing.T) {
	for _, name := range []string{iconRunning, iconRunningAsleep, iconSet, iconSetAsleep, iconWaiting, iconError, iconOff} {
		data, err := trayFiles.ReadFile("tray/" + name + ".png")
		if err != nil {
			t.Fatal(err)
		}
		img, err := png.Decode(bytes.NewReader(data))
		if err != nil {
			t.Fatalf("%s: %v", name, err)
		}
		if b := img.Bounds(); b.Dx() != 32 || b.Dy() != 32 {
			t.Fatalf("%s: size %v", name, b)
		}
		if _, _, _, a := img.At(0, 0).RGBA(); a != 0 {
			t.Fatalf("%s: the corner should be transparent", name)
		}
		white := func(x, y int) bool {
			r, g, b, _ := img.At(x, y).RGBA()
			return r>>8 >= 0xf0 && g>>8 >= 0xf0 && b>>8 >= 0xf0
		}
		if !white(9, 20) {
			t.Fatalf("%s: the window's frame should be white", name)
		}
		// The sun: green, blue or red by state, and none while off.
		r, g, b, _ := img.At(16, 17).RGBA()
		r, g, b = r>>8, g>>8, b>>8
		var ok bool
		switch name {
		case iconRunning, iconRunningAsleep:
			ok = g > r && g > b && g > 0x80
		case iconSet, iconSetAsleep:
			ok = b > r && b > g && b > 0x80
		case iconError:
			ok = r > 0x80 && r > 2*g && r > 2*b
		case iconWaiting:
			ok = r > g && g > b
		case iconOff:
			ok = r < 0x40 && g < 0x40 && b < 0x60
		}
		if !ok {
			t.Fatalf("%s: the middle's color does not show the state: %x %x %x", name, r, g, b)
		}
		ico, err := trayFiles.ReadFile("tray/" + name + ".ico")
		if err != nil || !bytes.Equal(ico[:4], []byte{0, 0, 1, 0}) {
			t.Fatalf("%s: not an ICO file: %v", name, err)
		}
		if len(trayIcon(name)) == 0 {
			t.Fatalf("%s: no icon for this system", name)
		}
	}
}
