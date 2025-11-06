on (release, keyPress "m") {
	if (_root.aSound.getVolume() > 0) {
		lastVol = _root.aSound.getVolume(); //Remember what the last value the volume was set at is so that we can restore it when unmuted
		_root.aSound.setVolume(0);
	} else {
		_root.aSound.setVolume(lastVol);
	}
}
on (keyPress "<Up>") {
	_root.aSound.setVolume(_root.aSound.getVolume() + 5);
	if (_root.aSound.getVolume() > 100) {
		_root.aSound.setVolume(100);
	}
}
on (keyPress "<Down>") {
	_root.aSound.setVolume(_root.aSound.getVolume() - 5);
	if (_root.aSound.getVolume() < 0) {
		_root.aSound.setVolume(0);
	}
}