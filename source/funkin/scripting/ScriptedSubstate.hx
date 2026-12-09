package funkin.scripting;

import funkin.backend.FallbackState;

@:nullSafety
class ScriptedSubstate extends funkin.backend.MusicBeatSubstate
{
	public static var lastScriptName:Null<String> = null;

	public function new(scriptName:String)
	{
		super();
		
		initStateScript(scriptName, false);
		scriptGroup.parent = this;

		if(scriptName != null && scriptName != '')
			lastScriptName = scriptName;
			
		scriptGroup.set('initScript', (path:String) -> {
			path = funkin.scripts.FunkinScript.getPath(path);
			if (!scriptGroup.exists(path)) initFunkinScriptForSubState(path);
		});

		scriptGroup.call('onLoad');
	}
	
	override function create()
	{
		super.create();
		
		if (!scripted)
		{
			if(lastScriptName != null) {
				openSubState(new ScriptedSubstate(lastScriptName));
			} 
			else {
				trace('failed to load ($scriptName)!\nDoes it exist?');
				close();
				// FlxG.switchState(() -> new FallbackState('failed to load ($scriptName)!\nDoes it exist?', () -> FlxG.switchState(MainMenuState.new)));
			}
			
			lastScriptName = null;
			return;
		}
		
		scriptGroup.call('onCreate');
	}
}
