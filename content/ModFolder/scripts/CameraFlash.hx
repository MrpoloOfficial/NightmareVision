using StringTools;

var flashSpr:FlxSprite;

function onCreatePost()
{
    flashSpr = new FlxSprite(-50, -50);
    flashSpr.makeGraphic(1, 1, FlxColor.WHITE);
    flashSpr.scale.set(FlxG.width + 100, FlxG.height + 100);
    flashSpr.updateHitbox();
    flashSpr.alpha = 0.0001;
    flashSpr.cameras = [camHUD];
    // flashSpr.blend = 0;
    insert(0, flashSpr);
}

function onEvent(name, v1, v2)
{
	v1 = v1.trim();
	v2 = v2.trim();

    if(name == "Camera Flash")
    {
        var v1Arr:Array<String> = [];
        if(v1.length > 0 && v1.contains(',')) {
            v1Arr = v1.split(',');
            for(value in v1Arr) value = value.trim();
        }

        v1Arr[0] ??= "#FFFFFF";
        v1Arr[1] ??= "1";
        v1Arr[2] ??= "false";

        if(!v1Arr[0].contains('#'))
            v1Arr[0] = '#' + v1Arr[0];
        
        v2 ??= "1";
        if(v2 == '') v2 = "1";

        FlxTween.cancelTweensOf(flashSpr);
        flashSpr.alpha = Std.parseFloat(v1Arr[1] ?? "1");
        flashSpr.color = FlxColor.fromString(v1Arr[0] ?? "#FFFFFF") ?? 0xFFFFFFFF;

	    if(!ClientPrefs.flashing) flashSpr.alpha = flashSpr.alpha / 4;

        v1Arr[2] = v1Arr[2].trim();
        
        remove(flashSpr);
        if(v1Arr[2] == "true")
            insert(9999, flashSpr);
        else insert(0, flashSpr);
        
        FlxTween.tween(flashSpr, {alpha: 0}, Std.parseFloat(v2), {ease: FlxEase.linear});
    }
}