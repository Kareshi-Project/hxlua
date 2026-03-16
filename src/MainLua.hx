package;

import lua.LuaScript;

import sys.FileSystem;
import sys.io.File;

class MainLua
{
	public static var instance:MainLua;

	public var scripts:Array<LuaScript> = [];
	public var scriptsFolder:String = "scripts/";

	public function new()
	{
		instance = this;
		loadAllScripts();
	}

	/**
	 * Carrega todos os scripts da pasta
	 */
	public function loadAllScripts()
	{
		if(!FileSystem.exists(scriptsFolder))
		{
			trace("Lua folder not found: " + scriptsFolder);
			return;
		}

		var files = FileSystem.readDirectory(scriptsFolder);

		for(file in files)
		{
			if(file.endsWith(".lua"))
			{
				var path = scriptsFolder + file;
				trace("Loading Lua Script: " + path);

				var script = new LuaScript(path);
				scripts.push(script);
			}
		}
	}

	/**
	 * Executa função em todos scripts
	 */
	public function call(event:String, ?args:Array<Dynamic>)
	{
		for(script in scripts)
		{
			script.call(event, args);
		}
	}

	/**
	 * Evento de criação
	 */
	public function onCreate()
	{
		call("onCreate");
	}

	/**
	 * Evento update
	 */
	public function onUpdate(elapsed:Float)
	{
		for(script in scripts)
		{
			script.reloadIfNeeded();
			script.onUpdate(elapsed);
		}
	}

	/**
	 * Evento de beat
	 */
	public function onBeat(beat:Int)
	{
		call("onBeat", [beat]);
	}

	/**
	 * Evento de step
	 */
	public function onStep(step:Int)
	{
		call("onStep", [step]);
	}

	/**
	 * Evento custom
	 */
	public function trigger(event:String, ?args:Array<Dynamic>)
	{
		call(event, args);
	}

	/**
	 * Destrói todos scripts
	 */
	public function destroy()
	{
		for(script in scripts)
		{
			script.destroy();
		}

		scripts = [];
	}

	/**
	 * Recarrega todos scripts
	 */
	public function reloadAll()
	{
		trace("Reloading all Lua scripts...");

		destroy();
		loadAllScripts();
	}

	/**
	 * Adiciona script manualmente
	 */
	public function addScript(path:String)
	{
		if(FileSystem.exists(path))
		{
			var script = new LuaScript(path);
			scripts.push(script);
		}
	}

	/**
	 * Remove script
	 */
	public function removeScript(path:String)
	{
		for(script in scripts)
		{
			if(script.file == path)
			{
				script.destroy();
				scripts.remove(script);
				break;
			}
		}
	}
}