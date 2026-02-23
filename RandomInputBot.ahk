#Requires AutoHotkey v2.0-a


;v SETTINGS v;
selTxt := "Select a module" ; text to display in GUI during module selection
goTxt := "Press ENTER to start random inputs" ; text to confirm when you're ready to start inputs

winW := 200 ; GUI width
winH := 360 ; GUI height
iDisp := 21 ; maximum amount of button inputs to display in GUI
mDisp := 5 ; max amount of mouse inputs, will replace with iDisp - 1 if there's no button inputs

minMs := 100 ; min wait between inputs, all times in milliseconds
maxMs := 333 ; max wait between inputs
minMsM := 10 ; minMs for mouse inputs
maxMsM := 500 ;maxMs for mouse inputs

multiC := 10 ; base percentage of pressing two buttons simultaneously

select := ["Select", "LCtrl"] ; default [label, key] for select button input
start := ["Start", "LShift"] ; default [label, key] for start button input
mods := [ ; list of modules to include in format [name, [labels], [keys], [selectLabel, startLabel], [select?, start?], mouse boundaries[x, y, w, h], program, program window size[x, y, w, h], [motion labels], [motion keys]]
	["NES, GB, GBC", ["←", "↑", "→", "↓", "B", "A"], ["Left", "Up", "Right", "Down", "Z", "X"],, [1, 0]],
	["SNES, GBA", ["←", "↑", "→", "↓", "A", "B", "L", "R"], ["Left", "Up", "Right", "Down", "Z", "X", "Q", "W"]],
	["Nintendo 64", ["+←", "+↑", "+→", "+↓", "J←", "J↑", "J→", "J↓", "C←", "C↑", "C→", "C↓", "A", "B", "L", "R", "Z", "J↑", "J→", "J↓", "J←", "A", "B", "L", "R", "Z", "A", "B", "L", "R", "Z", "A", "B", "L", "R", "Z"], ["Left", "Up", "Right", "Down", "F", "T", "H", "G", "J", "I", "L", "K", "Z", "X", "Q", "W", "E", "F", "T", "H", "G", "Z", "X", "Q", "W", "E", "Z", "X", "Q", "W", "E", "Z", "X", "Q", "W", "E"],, [0, 4]],
	["GameCube", ["+←", "+↑", "+→", "+↓", "J←", "J↑", "J→", "J↓", "C←", "C↑", "C→", "C↓", "A", "B", "X", "Y", "L", "R", "J←", "J↑", "J→", "J↓", "A", "B", "X", "Y", "L", "R", "A", "B", "X", "Y", "L", "R", "A", "B", "X", "Y", "L", "R"], ["Left", "Up", "Right", "Down", "F", "T", "H", "G", "J", "I", "L", "K", "Z", "X", "A", "S", "Q", "W", "F", "T", "H", "G", "Z", "X", "A", "S", "Q", "W", "Z", "X", "A", "S", "Q", "W", "Z", "X", "A", "S", "Q", "W"],, [0, 4]],
	["🖱️DS (melonDS)", ["←", "↑", "→", "↓", "A", "B", "X", "Y", "L", "R"], ["Left", "Up", "Right", "Down", "Z", "X", "A", "S", "Q", "W"],, [1, 1], [114, 369, 442, 633], "ahk_exe melonDS.exe", [500, 100, 500 ,898]],
]


;v CODE STARTS HERE v;
CoordMode "Mouse", "Client"

iCount := 0
iHist := []
iHistP := []
iHistT := []
modList := []

riGui := Gui()
riGui.OnEvent("Close", exitGui)
riGui.BackColor := "333333"
riGui.Show("x0 y0 w" . winW . " h" . winH)
riGui.SetFont("cFFFFFF s12", "Courier")
inpTxt := riGui.Add("Text", "x0 y0 w" . winW . " h" . winH - 20, selTxt)
msTxt := riGui.Add("Text", "x0 y" . winH - 100 . " w" . winW . " h100", "Mouse:")
Loop mods.Length {
	modList.Push(mods[A_Index][1])
}
modBox := riGui.Add("ListBox", "Choose1 c000000 x0 y20 w" . winW . " h" . winH - 120, modList)
ssOn := riGui.Add("CheckBox", "Checked x0 y" . winH - 100 . " w" . winW . " h20", "Select and Start?")
btOn := riGui.Add("CheckBox", "Checked x0 y" . winH - 80 . " w" . winW . " h20", "Buttons?")
mmOn := riGui.Add("CheckBox", "Checked x0 y" . winH - 60 . " w" . winW . " h20", "Mouse?")
mcOn := riGui.Add("CheckBox", "Checked x0 y" . winH - 40 . " w" . winW . " h20", "Motion?")
okBtn := riGui.Add("Button", "x0 y" . winH - 20 . " w" . winW . " h20", "OK")
okBtn.OnEvent("Click", moduleSelect)
bakBtn := riGui.Add("Button", "x0 y" . winH - 20 . " w" . winW . " h20", "Back")
bakBtn.OnEvent("Click", moduleBack)
ControlHide msTxt
ControlHide bakBtn

Enter:: {
	RandomInputs(modBox.Value)
}

moduleSelect(info, href) {
	ControlHide modBox
	ControlHide ssOn
	ControlHide btOn
	ControlHide mmOn
	ControlHide mcOn
	ControlHide okBtn
	ControlShow bakBtn
	ControlSetText goTxt, inpTxt
	inpTxt.Redraw()
	bakBtn.Redraw()
}

moduleBack(info, href) {
	ControlShow modBox
	ControlShow ssOn
	ControlShow btOn
	ControlShow mmOn
	ControlShow mcOn
	ControlShow okBtn
	ControlHide bakBtn
	ControlSetText selTxt, inpTxt
	modBox.Redraw()
	ssOn.Redraw()
}

RandomInputs(module) {
	ControlHide bakBtn
	ControlSetText "", inpTxt
	
	if (btOn.Value > 0) {
		iLabel := mods[module][2]
		iKey := mods[module][3]
	} else {
		iLabel := []
		iKey := []
	}
	if (ssOn.Value > 0) {
		if (mods[module].Has(4)) {
			select[1] := mods[module][4][1]
			start[1] := mods[module][4][2]
		}
		if (mods[module].Has(5)) {
			tSS := mods[module][5]
		} else {
			tSS := [1, 1]
		}
		Loop tSS[1] {
			iLabel.Push(select[1])
			iKey.Push(select[2])
		}
		Loop tSS[2] {
			iLabel.Push(start[1])
			iKey.Push(start[2])
		}
	}
	if (mcOn.Value > 0 &&mods[module].Has(9) && mods[module].Has(10)) {
		Loop mods[module][10].Length {
			iLabel.Push(mods[module][9][A_Index])
			iKey.Push(mods[module][10][A_Index])
		}
	}
	iCount := iLabel.Length
	
	if (mmOn.Value > 0 && mods[module].Has(6) && mods[module].Has(7) && mods[module].Has(8)) {
		RandomMouse(mods[module][6][1], mods[module][6][2], mods[module][6][3], mods[module][6][4], mods[module][7], mods[module][8][1], mods[module][8][2], mods[module][8][3], mods[module][8][4], iCount)
	}
	
	if (iCount > 0) {
		Loop {
			multi := Random(0, 99)
			time := Random(minMs, maxMs)
			rand := Random(1, iCount)
			randP := Random(1, iCount)
			
			iHist.Push(rand)
			iHistT.Push(time)
			
			if (multi < multiC && iKey[randP] != iKey[rand]) {
				iHistP.Push(randP)
			} else {
				iHistP.Push(0)
			}
			if (iHist.Length > iDisp) {
				iHist.RemoveAt(1)
				iHistP.RemoveAt(1)
				iHistT.RemoveAt(1)
			}
			iStr := ""
			iIndex := 0
			Loop iHist.Length {
				iIndex++
				if (iHistP[iIndex] > 0) {
					iStr .= iLabel[iHist[iIndex]] . " + " . iLabel[iHistP[iIndex]] . " (" . iHistT[iIndex] . "ms)`n"
				} else {
					iStr .= iLabel[iHist[iIndex]] . " (" . iHistT[iIndex] . "ms)`n"
				}
			}
			ControlSetText iStr, inpTxt
			
			SendInput "{" . iKey[iHist[iHist.Length]] . " down}"
			if (iHistP[iHistP.Length] > 0) {
				SendInput "{" . iKey[iHistP[iHistP.Length]] . " down}"
			}
			Sleep time
			SendInput "{" . iKey[iHist[iHist.Length]] . " up}"
			if (iHistP[iHistP.Length] > 0) {
				SendInput "{" . iKey[iHistP[iHistP.Length]] . " up}"
			}
		}
	}
}

RandomMouse(x0, x1, y0, y1, wn, wx, wy, ww, wh, ic) {
	WinActivate wn
	WinMove wx, wy, ww, wh, wn
	
	ControlShow msTxt
	
	if (ic > 0) {
		global iDisp -= 5
		inpTxt.Move(,,,winH - 100)
	} else {
		ControlHide inpTxt
		global mDisp := iDisp - 1
		msTxt.Move(,0,,winH)
	}
	
	rm :=
	(
	"SendMode `"Event`"
	lms := Worker(A_MainThreadID)['minMsM']
	hms := Worker(A_MainThreadID)['maxMsM']
	mDisp := Worker(A_MainThreadID)['mDisp']
	msTxt := Worker(A_MainThreadID)['msTxt']
	msTxtB := msTxt.Value
	msTxtS := ''
	ma := 1
	
	mHist := []
	mHistX := []
	mHistY := []
	mHistT := []

	x0 := " . x0 . "
	x1 := " . x1 . "
	y0 := " . y0 . "
	y1 := " . y1 . "
	mx := x0
	my := y0
	MouseMove mx, my, 0
	
	Loop {
		mx := Random(x0, x1)
		my := Random(y0, y1)
		ms := Random(lms, hms)
		
		mHist.Push(ma)
		Switch ma
		{
			Case 1, 2, 6:
				mHistX.Push(mx)
				mHistY.Push(my)
			Default:
				mHistX.Push(cmx)
				mHistY.Push(cmy)
		}
		mHistT.Push(ms)
		if (mHist.Length > mDisp) {
			mHist.RemoveAt(1)
			mHistX.RemoveAt(1)
			mHistY.RemoveAt(1)
			mHistT.RemoveAt(1)
		}
		mStr := msTxtB . '``n'
		mIndex := 0
		Loop mHist.Length {
			mIndex++
			Switch mHist[mIndex]
			{
				Case 1, 2:
					mStr .= 'Move'
				Case 3, 4:
					mStr .= 'Tap'
				Case 5:
					mStr .= 'Hold'
				Case 6:
					mStr .= 'Drag'
				Default:
					mStr .= 'Stay'
			}
			mStr .= ' ' . mHistX[mIndex] - x0 . ',' . mHistY[mIndex] - y0 . ' (' . mHistT[mIndex] . 'ms)``n'
		}
		ControlSetText mStr, msTxt
		
		Switch ma
		{
			Case 1, 2:
				cmx := mx
				cmy := my
				MouseMove mx, my, 10
				Sleep ms
			Case 3, 4:
				Click
				Sleep ms
			Case 5:
				SendInput('{LButton down}')
				Sleep ms
				SendInput('{LButton up}')
			Case 6:
				cmx := mx
				cmy := my
				SendInput('{LButton down}')
				MouseMove mx, my, 10
				SendInput('{LButton up}')
				Sleep ms
		}
		ma := Random(1, 6)
	}"
	)
	NewThread rm
}

Esc::exitGui(0)

exitGui(g) {
	ExitApp
}