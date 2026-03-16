package lua;

import hxlua.Lua;
import hxlua.LuaL;
import hxlua.Types;

import sys.FileSystem;
import sys.io.File;

class LuaScript
{
	public var file:String;
	public var state:Dynamic;
	public var loaded:Bool = false;
	public var lastModified:Float = 0;

	public function new(path:String)
	{
		file = path;
		init();
	}

	function init()
	{
		state = LuaL.newstate();
		LuaL.openlibs(state);

		loadScript();
	}

	public function loadScript()
	{
		if(!FileSystem.exists(file))
		{
			trace("LuaScript: file not found -> " + file);
			return;
		}

		var result = LuaL.dofile(state, file);

		if(result != 0)
		{
			trace("Lua error loading " + file);
			trace(Lua.tostring(state, -1));
			return;
		}

		loaded = true;
		lastModified = FileSystem.stat(file).mtime.getTime();

		call("onCreate");
	}

	public function reloadIfNeeded()
	{
		if(!FileSystem.exists(file)) return;

		var time = FileSystem.stat(file).mtime.getTime();

		if(time != lastModified)
		{
			trace("LuaScript: Reloading " + file);

			Lua.close(state);
			init();
		}
	}

	public function call(func:String, ?args:Array<Dynamic>):Dynamic
	{
		if(!loaded) return null;

		Lua.getglobal(state, func);

		if(!Lua.isfunction(state, -1))
		{
			Lua.pop(state, 1);
			return null;
		}

		var argCount = 0;

		if(args != null)
		{
			for(a in args)
			{
				pushValue(a);
				argCount++;
			}
		}

		var result = Lua.pcall(state, argCount, 1, 0);

		if(result != 0)
		{
			trace("Lua runtime error: " + Lua.tostring(state, -1));
			return null;
		}

		var ret = getValue(-1);
		Lua.pop(state, 1);

		return ret;
	}

	function pushValue(v:Dynamic)
	{
		switch(Type.typeof(v))
		{
			case TInt:
				Lua.pushinteger(state, v);

			case TFloat:
				Lua.pushnumber(state, v);

			case TBool:
				Lua.pushboolean(state, v);

			case TClass(String):
				Lua.pushstring(state, v);

			default:
				Lua.pushnil(state);
		}
	}

	function getValue(index:Int):Dynamic
	{
		if(Lua.isnumber(state, index))
			return Lua.tonumber(state, index);

		if(Lua.isboolean(state, index))
			return Lua.toboolean(state, index);

		if(Lua.isstring(state, index))
			return Lua.tostring(state, index);

		return null;
	}

	public function onUpdate(elapsed:Float)
	{
		call("onUpdate", [elapsed]);
	}

	public function onBeat(beat:Int)
	{
		call("onBeat", [beat]);
	}

	public function onStep(step:Int)
	{
		call("onStep", [step]);
	}

	public function destroy()
	{
		if(state != null)
		{
			Lua.close(state);
			state = null;
		}
	}
}
