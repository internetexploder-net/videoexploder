on (release, keyPress "<Space>") {
	if (_root.mainvid_container.u_replay._visible) {
		_root.netStrm.seek(0);
	} else {
		_root.togglePlay();
	}
}