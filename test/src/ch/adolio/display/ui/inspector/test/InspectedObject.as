// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023-2026 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio.display.ui.inspector.test
{
	import starling.display.BlendMode;
	import starling.textures.Texture;

	/**
	 * An object with a member of each kind handled by the object inspector.
	 */
	public class InspectedObject
	{
		// primitive fields
		public var flag:Boolean = true;
		public var ratio:Number = 2;
		public var count:int = 20;
		public var amount:uint = 50;
		public var label:String = "label";

		// numeric fields with special values
		public var offset:Number = -5;
		public var unknown:Number = NaN;
		public var unlimited:Number = Infinity;
		public var small:int = 3;
		public var smallest:int = int.MIN_VALUE;
		public var largest:uint = uint.MAX_VALUE;

		// fields recognized by name
		public var tintColor:uint = 0x336699;
		public var blendMode:String = BlendMode.ADD;
		public var alpha:Number = 0.5;
		public var rotation:Number = Math.PI / 2;

		// fields with inspection metadata
		[Inspectable(min=1, max=3, step=0.5)]
		public var tuned:Number = 2;

		[Inspectable(min=3, max=1, step=0.5)]
		public var invertedTuned:Number = 2;

		// references
		public var child:Object = new Object();
		public var missing:Object = null;
		public var texture:Texture;

		// methods calls
		public var actionCalls:int = 0;

		// accessors
		private var _total:Number = 4;
		private var _writeOnly:Number = 0;

		public function get total():Number
		{
			return _total;
		}

		public function get readOnlyTexture():Texture
		{
			return texture;
		}

		public function set writeOnly(value:Number):void
		{
			_writeOnly = value;
		}

		public function animate():void
		{
			// nothing to animate
		}

		public function doAction():void
		{
			actionCalls++;
		}

		public function doActionWith(value:int):void
		{
			actionCalls += value;
		}

		public function dispose():void
		{
			// nothing to dispose
		}
	}
}
