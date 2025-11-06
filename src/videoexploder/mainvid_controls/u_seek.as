on (press) {
	_root.adjustSeek = true;
}
on (release) {
	_root.adjustSeek = false;
}
on (keyPress "<Left>") {
	_root.netStrm.seek(_root.netStrm.time - 5);
}
on (keyPress "<Right>") {
	_root.netStrm.seek(_root.netStrm.time + 5);
}
on (rollOver, dragOver) {
	_root.timeDispOverride = true;
	this.u_seek_cursor._visible = true;
	_root.mainvid_controls.u_ctime_anim.gotoAndStop(2);
}
on (rollOut, dragOut) {
	_root.adjustSeek = false;
	_root.timeDispOverride = false;
	this.u_seek_cursor._visible = false;
	_root.mainvid_controls.u_ctime_anim.gotoAndStop(1);
}