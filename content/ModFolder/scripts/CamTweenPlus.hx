import Formula;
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

function calculateMath(expr:String):Float
{
    var formula:Formula = expr;
	return formula.toFloat();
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

            value1 = value1.replace('dadx', getCharacterCameraPos(dad).x);
            value1 = value1.replace('gfx', gf.getMidpoint().x + (gf.cameraPosition[0] + girlfriendCameraOffset[0]));
            value1 = value1.replace('bfx', getCharacterCameraPos(boyfriend).x);

            value1 = value1.replace('dady', getCharacterCameraPos(dad).y);
            value1 = value1.replace('gfy', gf.getMidpoint().y + (gf.cameraPosition[1] + girlfriendCameraOffset[1]));
            value1 = value1.replace('bfy', getCharacterCameraPos(boyfriend).y);

            value1 = value1.replace('camx', game.camFollow.x);
            value1 = value1.replace('camy', game.camFollow.y);
            value1 = value1.replace('camzoom', game.defaultCamZoom);

			var coords:Array<String> = value1.split(',');
            for(i => value in coords) coords[i] = value.trim();
			for(i => value in coords)
			{
				if(value.contains('+') || value.contains('-') || value.contains('*') || value.contains('/'))
					coords[i] = Std.string(calculateMath(value));
			}

			var timing:Array<String> = value2.split(',');
            for(i => value in timing) timing[i] = value.trim();

        	var isOffset:Bool = (timing[2] == "true" || timing[2] == "yes" || timing[2] == true);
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
                if(Math.isNaN(x)) x = (isOffset ? 0.0 : game.camFollow.x);

				var y:Float = Std.parseFloat(coords[1]);
                if(Math.isNaN(y)) y = (isOffset ? 0.0 : game.camFollow.y);

				var time:Float = Std.parseFloat(timing[0]);
                if(Math.isNaN(time)) time = 1.0;
                
				var easingMethod:Null<Float> = CoolUtil.getEaseFromString(timing[1] ?? 'linear') ?? FlxEase.linear;
				
                cancelMoveTween();
				FlxTween.tween(game.camFollow, {x: (isOffset ? game.camFollow.x + x : x), y: (isOffset ? game.camFollow.y + y : y)}, time, {ease: easingMethod});
				
				if(coords.length == 3)
				{
					var zoom:Float = Std.parseFloat(coords[2]);
                    if(Math.isNaN(zoom)) zoom = game.defaultCamZoom;
					
                    cancelZoomTween();
					FlxTween.tween(FlxG.camera, {zoom: zoom}, time, { ease: easingMethod, onUpdate: adjustZoom, onComplete: (_) -> FlxTimer.wait(0, adjustZoom)});
				}
			}
	}
}