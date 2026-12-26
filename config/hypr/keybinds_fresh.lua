-- Fresh test file
local home = os.getenv("HOME")

-- Most basic bind possible
hl.bind("SUPER + T", hl.dsp.exec_cmd("notify-send 'FRESH TEST WORKS'"))