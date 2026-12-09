package funkin.scripting;

import flixel.addons.transition.FlxTransitionableState;
import funkin.backend.FallbackState;

@:nullSafety
class ScriptedState extends MusicBeatState
{
	public static var lastScriptName:Null<String> = null;

	/**
	 * Static Variables (but in a shitty way)
	 * 
	 * Instead of doing this:
	 * `static var example_variable:Bool = false`
	 * 
	 * You do this:
	 * `var example_variable:Bool = staticVariables.get('example_variable') ?? false`
	 * 
	 * this means you have to save `example_variable` in `staticVariables` later
	 * I apologies if this sucks ass, this is the quickest solution i had
	 */
	public static var staticVariables:Map<String, Dynamic> = [];

	public function new(scriptName:String)
	{
		super();
		
		initStateScript(scriptName, false);
		scriptGroup.parent = this;

		if(scriptName != null && scriptName != '')
			lastScriptName = scriptName;
			
		scriptGroup.set('initScript', (path:String) -> {
			path = funkin.scripts.FunkinScript.getPath(path);
			if (!scriptGroup.exists(path)) initFunkinScriptForState(path);
		});

		scriptGroup.call('onLoad');
	}
	
	override function create()
	{	
		if (!scripted)
		{
			if(lastScriptName != null) {
				FlxTransitionableState.skipNextTransOut = FlxTransitionableState.skipNextTransIn = true;
				FlxG.switchState(() -> new ScriptedState(lastScriptName));
			} 
			else FlxG.switchState(() -> new FallbackState('failed to load ($scriptName)!\nDoes it exist?', () -> FlxG.switchState(MainMenuState.new)));

			lastScriptName = null;
			return;
		}
		
		super.create();
		
		scriptGroup.call('onCreate');
	}
}
