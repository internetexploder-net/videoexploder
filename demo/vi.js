fw = 480;
fh = 390;
AspectRatio = fw / fh;
bodyMain.innerHTML = '<embed swliveconnect="true" width="480" height="390" src="videoexploder.swf" FlashVars="videoFile=' + fileName + '" id="flash">';
function s_modify(amount) {
	document.getElementById("flash").setAttribute('width', (Number(document.getElementById("flash").getAttribute('height')) + amount) * AspectRatio);
	document.getElementById("flash").setAttribute('height', Number(document.getElementById("flash").getAttribute('height')) + amount);
}
function s_fit() {
	s_reset();
	if (IEHacks) { //TODO: Is this required in IE 8?
		fitHeight = document.documentElement.clientHeight;
	} else {
		fitHeight = window.innerHeight;
	}
	s_modify((fitHeight - 57) - fh);
}
function s_reset() {
	document.getElementById("flash").setAttribute('width', fw);
	document.getElementById("flash").setAttribute('height', fh);
}