using StringTools;

// originally the CamTween event from VS IMPOSTOR (original written by ike/clowfoe)
// edited with more stuff by Mr Polo

function cancelMoveTween()
{
    FlxTween.cancelTweensOf(FlxG.camera, ['x', 'y']);
    FlxTween.cancelTweensOf(game.camFollow, ['x', 'y']);
}

function cancelZoomTween()
{
    FlxTween.cancelTweensOf(FlxG.camera, ['zoom']);
}

function adjustZoom()
{
    game.defaultCamZoom = FlxG.camera.zoom;
}

function onEvent(eventName:String, value1:String, value2:String)
{
	switch (eventName)
	{
		case 'CamTweenPlus':
			if(value1 == '') {
				game.isCameraOnForcedPos = false;
				return;
			} else if(value1.toLowerCase() == 'cancelmove') {
                cancelMoveTween();
                return;
            } else if(value1.toLowerCase() == 'cancelzoom') {
                cancelZoomTween();
                return;
            }

            value1 = value1.toLowerCase();
            value2 = value2.toLowerCase();

			// stupid ---
			value1 = value1.replace('girlfriend', 'gf');
			value1 = value1.replace('opponent', 'dad');
			value1 = value1.replace('daddy', 'dad'); // why
			value1 = value1.replace('boyfriend', 'bf');
			value1 = value1.replace('player', 'bf');
			// stupid ---

			var allowedToMath:Bool = false;
			for(str in ['dad', 'gf', 'bf', 'cam']) {
				if(value1.contains(str)) {
					allowedToMath = true;
					break;
				}
			}

            value1 = value1.replace('dadx', getCharacterCameraPos(dad).x);
            if(gf != null) value1 = value1.replace('gfx', gf?.getMidpoint().x + (gf?.cameraPosition[0] + girlfriendCameraOffset[0]));
            value1 = value1.replace('bfx', getCharacterCameraPos(boyfriend).x);

            value1 = value1.replace('dady', getCharacterCameraPos(dad).y);
            if(gf != null) value1 = value1.replace('gfy', gf?.getMidpoint().y + (gf?.cameraPosition[1] + girlfriendCameraOffset[1]));
            value1 = value1.replace('bfy', getCharacterCameraPos(boyfriend).y);

            value1 = value1.replace('camx', game.camFollow.x);
            value1 = value1.replace('camy', game.camFollow.y);
            value1 = value1.replace('camzoom', game.defaultCamZoom);

			var coords:Array<String> = value1.split(',');
            for(i => value in coords) coords[i] = value.trim();
			if(allowedToMath)
			{
				for(i => value in coords) {
					if(value.contains('+') || value.contains('-') || value.contains('*') || value.contains('/'))
						coords[i] = Std.string(evaluateToFloat(value));
				}
			}

			var timing:Array<String> = value2.split(',');
            for(i => value in timing) timing[i] = value.trim();

        	if(coords.length > 1) game.isCameraOnForcedPos = true;
			
			if(value2 == '') // Instant
			{
				var x:Float = Std.parseFloat(coords[0]);
				var y:Float = Std.parseFloat(coords[1]);
                if(Math.isNaN(x)) x = game.camFollow.x;
                if(Math.isNaN(y)) y = game.camFollow.y;

			    cancelMoveTween();
				game.camFollow.setPosition(x, y);

				if(coords.length == 3)
				{
					var zoom:Float = Std.parseFloat(coords[2]);
                    if(Math.isNaN(zoom)) zoom = game.defaultCamZoom;
                    
			        cancelZoomTween();
					FlxG.camera.zoom = game.defaultCamZoom = zoom;
				    FlxG.camera.snapToTarget();
				}
			}
            else if(coords.length == 1) // Zoom only
            {
				var zoom:Float = Std.parseFloat(coords[0]);
                if(Math.isNaN(zoom)) zoom = game.defaultCamZoom;

				var time:Float = Std.parseFloat(timing[0]);
                if(Math.isNaN(time)) time = 1.0;

				var easingMethod:Null<Float> = CoolUtil.getEaseFromString(timing[1] ?? 'linear') ?? FlxEase.linear;
				
                cancelZoomTween();
				FlxTween.tween(FlxG.camera, {zoom: zoom}, time, {ease: easingMethod, onUpdate: adjustZoom, onComplete: (_) -> FlxTimer.wait(0, adjustZoom)});
			}
            else if((coords.length == 2 || coords.length == 3)) // Move (and Zoom)
            {
				var x:Float = Std.parseFloat(coords[0]);
                if(Math.isNaN(x)) x = game.camFollow.x;

				var y:Float = Std.parseFloat(coords[1]);
                if(Math.isNaN(y)) y = game.camFollow.y;

				var time:Float = Std.parseFloat(timing[0]);
                if(Math.isNaN(time)) time = 1.0;
                
				var easingMethod:Null<Float> = CoolUtil.getEaseFromString(timing[1] ?? 'linear') ?? FlxEase.linear;
				
                cancelMoveTween();
				FlxTween.tween(game.camFollow, {x: x, y: y}, time, {ease: easingMethod});
				
				if(coords.length == 3)
				{
					var zoom:Float = Std.parseFloat(coords[2]);
                    if(Math.isNaN(zoom)) zoom = game.defaultCamZoom;
					
                    cancelZoomTween();
					FlxTween.tween(FlxG.camera, {zoom: zoom}, time, {ease: easingMethod, onUpdate: adjustZoom, onComplete: (_) -> FlxTimer.wait(0, adjustZoom)});
				}
			}
	}
}

/**
 * pretty self explanatory ngl,
 * a LOT of help from the `haxpression` and `Formula` libraries.
 * (btw this is VERY limited and WILL break if not used correctly)
 */
function evaluateToFloat(expr:String):Float
{
	var mathStr:String = expr.replace(' ', '');
	var markers:Array<String> = [];

	var i:Int = 0;
	while(i < mathStr.length)
	{
		var char:String = mathStr.charAt(i);
		if(char >= '0' && char <= '9')
		{
			var start:Int = i;
			while (i < mathStr.length && (mathStr.charAt(i) >= '0' && mathStr.charAt(i) <= '9' || mathStr.charAt(i) == '.')) i++;
			markers.push(Std.parseFloat(mathStr.substring(start, i)));
		} else {
			markers.push(char);
			i++;
		}
	}

	var result:Float = markers[0];
	var prevOperation:String = "";

	for(j in 1...markers.length)
	{
		var marker:String = markers[j];
		if(j % 2 == 1)
			prevOperation = marker;
		else {
			var num:Float = marker;
			switch (prevOperation) {
				case "+": result += num;
				case "-": result -= num;
				case "*": result *= num;
				case "/": result /= num;
				default: trace("tf is this operation? [" + prevOperation + "]");
			}
		}
	}
	return result;
}
