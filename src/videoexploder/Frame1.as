var aSound:Sound = new Sound(); //Ruffle does not update video sound when a global sound object's volume is changed, hopefully this is fixed
var captionData:Array = [""];
timeDispOverride = false;
isPaused = false;
adjustVol = false;
adjustSeek = false;
captionWaitTimer = false;
lastTime = 0;
captionTimeIndex = 1;
captionsStarted = false;
captionsRunning = false;
byteDisplayObj._visible = false;
statDisplayObj._visible = false;
_root.mainvid_controls.u_seek.u_seek_cursor._visible = false;
_root.mainvid_container.u_replay._visible = false;
_root.mainvid_container.u_capbox._visible = false;
var vLoader:LoadVars = new LoadVars(); //Used for loading captions
vLoader.onData = function(captionDataRaw:String) { //We want the raw response data, not for Flash to try to parse it itself
	if (captionDataRaw == undefined) {
		showError("Error loading caption data.");
	} else {
		captionData = captionDataRaw.split("`");
		captionData.push("9999"); //awful hack, can't be bothered to fix properly right now
		captionsRunning = true;
	}
}
vLoader.onHTTPStatus = function(httpStatus:Number) {
	if (httpStatus == 404) { //TODO: I don't think this works?
		showError("Captions for this video were not found.");
	}
}
function padTimeDisplay(time) { //We display times as mm:ss, this does not show hours properly (which it probably doesn't need to)
	if (time.length < 2) {
		return "0" + time;
	} else {
		return time;
	}
}
function loadCaptions() {
	vLoader.load("/iesf/" + videoFile.split(".flv").join(".iesf")); //IESF capttion data is stored in /iesf/ directory on server, same name as video file
}
_root.onEnterFrame = function() { //Flash is set to 20FPS here, so runs 20 times per sec.
	if (Math.floor(netStrm.time) > seekTotal) { //Prevent seek bar from going off screen if video time in metadata is wrong
		seekTotal = Math.floor(netStrm.time);
	}
	_root.mainvid_controls.u_seek.u_seek_cursor._x = _root.mainvid_controls.u_seek._xmouse;
	if (mainvid_container.u_buffer._visible == true) { 
		_root.mainvid_container.u_buffer.u_buffer_bar._xscale = (_root.netStrm.bufferLength / 5) * 100;
	}
	_root.mainvid_controls.u_seek.u_seek_bar._xscale = (Math.floor(netStrm.time) / seekTotal) * 100;
	_root.mainvid_controls.u_vol.u_vol_bar._xscale = aSound.getVolume();
	_root.mainvid_controls.u_seek.u_seek_loaded._xscale = (Math.floor(_root.netStrm.bytesLoaded) / _root.netStrm.bytesTotal) * 100;
	if (adjustVol && _root.mainvid_controls.u_vol._xmouse >= 0) {
		if (_root.mainvid_controls.u_vol._xmouse > 80){
			_root.aSound.setVolume(100); //Makes it so dragging the mouse past the length of the volume bar too fast still maxes it out, only done for the upper end.
		} else {
			_root.aSound.setVolume((_root.mainvid_controls.u_vol._xmouse / _root.mainvid_controls.u_vol._width) * 100);
		}
	}
	if (adjustSeek) { //Seek video while dragging mouse on seek bar
		_root.netStrm.seek(Math.floor((Math.floor(_root.mainvid_controls.u_seek._xmouse) / _root.mainvid_controls.u_seek._width) * _root.seekTotal));
	}
	if (timeDispOverride) {
		curTimeVal = (_root.mainvid_controls.u_seek._xmouse / _root.mainvid_controls.u_seek._width) *  _root.seekTotal; //If we are hovering over seek bar, show time as seek time instead
	} else {
		curTimeVal = netStrm.time;
	}
	curTimeDisplay = padTimeDisplay(String(Math.floor(curTimeVal / 60))) + ":" + padTimeDisplay(String(Math.floor(curTimeVal % 60)));
	byteDisplay = _root.netStrm.bytesLoaded + "/" + _root.netStrm.bytesTotal + " at " + _root.netStrm.time + "sec buffer " + _root.netStrm.bufferLength + "sec";
	if (captionsRunning) { //Mostly copied from IESF JavaScript with slight modifications, pretty bad.
		if (captionWaitTimer) {
			captionWaitTimer = false;
			if (netStrm.time < lastTime) { //Reset the index when we've seeked backwards so we can just go through everything again, super inefficient, but so is this entire thing.
				captionTimeIndex = 1;
			}
			if (netStrm.time >= Number(captionData[captionTimeIndex])) {
				cPrefix = "";
				cAppendix = "";
				while (netStrm.time >= Number(captionData[captionTimeIndex])) {
					captionTimeIndex += 2;
				}
				thisCaption = captionData[captionTimeIndex - 1]; //We want the last item because the current item in captionTimeIndex is the time of the next caption
				if (captionData[captionTimeIndex - 1].charCodeAt(0) == 126) { //126 Indicates the tilde "~" character, emphasize this caption
					cPrefix = "<i>";
					cAppendix = "</i>"; //Weirdly, Flash actually lets you do this.
					thisCaption = thisCaption.substring(1);
				}
				captionDisplay = cPrefix + thisCaption + cAppendix;
			}
			lastTime = netStrm.time;
		}
		captionWaitTimer = !captionWaitTimer; //Runs the caption script every other frame rather than every frame to prevent slowing shit to a crawl.
	}
}
function showAbout() {
	getURL("http://www.internetexploder.net/help/videoexploder.html", "_blank");
}
function togglePlay() {
	isPaused = !isPaused;
	_root.netStrm.pause(isPaused);
}
function showHelp() {
	getURL("http://www.internetexploder.net/help/videoexploder_controls.html", "_blank");
}
function showError(estr) {
	recentError = "<i>" + estr;
	_root.mainvid_controls.u_err_anim.play();
}
function toggleStats() {
	statDisplayObj._visible = !statDisplayObj._visible;
	byteDisplayObj._visible = !byteDisplayObj._visible;
}
//menu
var mMenu:ContextMenu = new ContextMenu();
mMenu.hideBuiltInItems();
mMenu.customItems.push(new ContextMenuItem("videoexploder - a part of internetexploder.net", showAbout));
mMenu.customItems.push(new ContextMenuItem("Help!", showHelp));
//mMenu.customItems.push(new ContextMenuItem("Play/Pause", togglePlay));
mMenu.customItems.push(new ContextMenuItem("Toggle debug info", toggleStats));
_root.menu = mMenu;
//A lot of the shit below was stolen from Macromedia's AS2 guides
var netCon:NetConnection = new NetConnection(); //NetConnection for video
netCon.connect(null); //Creates local streaming connection
var netStrm:NetStream = new NetStream(netCon); //Attach NetConnection we just made to a new NetStream
netStrm.onStatus = function(infoObject:Object) {
	statDisplayObj.text += infoObject.code + " at " + this.time + "sec\n"; //Log statuses in debug menu
	switch (infoObject.code) {
		case "NetStream.Buffer.Full":
		mainvid_container.u_buffer._visible = false;
		break;
		case "NetStream.Seek.Notify":
		_root.mainvid_container.u_replay._visible = false;
		break;
		case "NetStream.Buffer.Empty":
		mainvid_container.u_buffer._visible = true;
		showError("Video is buffering, please wait...");
		break;
		case "NetStream.Play.StreamNotFound":
		showError("The video you are trying to play does not exist.");
		break;
		case "NetStream.Seek.InvalidTime":
		showError("Can't seek here, this part of the video hasn't loaded yet.");
		break;
		case "NetStream.Play.Stop":
		_root.mainvid_container.u_replay._visible = true;
		break;
	}
};
mainvid_container.mainvid.attachVideo(netStrm); //Attach NetStream object to video container
netStrm.setBufferTime(5); //It is worth noting that Ruffle does not seem to support getting the video buffer length, and always returns the buffer time set here.
netStrm.play("/flv/" + videoFile); //flashVar "videoFile" must be defined in HTML
//netStrm.play("http://localhost:8000/flv/VIDEOTESTFILE240.flv");

netStrm.onMetaData = function(infoObject:Object) { //Set video total time when we get metadata
	seekTotal = Math.floor(infoObject["duration"]);
	totTimeDisplay = padTimeDisplay(String(Math.floor(infoObject["duration"] / 60))) + ":" + padTimeDisplay(String(Math.floor(infoObject["duration"] % 60)));
};