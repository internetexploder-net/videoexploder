on (release, keyPress "c") {
	if (!_root.captionsStarted) {
		_root.captionsStarted = true;
		_root.loadCaptions();
	}
	_root.mainvid_container.u_capbox._visible = !_root.mainvid_container.u_capbox._visible;
}
