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
	import starling.display.DisplayObject;
	import starling.events.Touch;
	import starling.events.TouchEvent;
	import starling.events.TouchPhase;

	/**
	 * Simulates the touches of the user, by dispatching touch events on the touched objects.
	 */
	public class TouchSimulator
	{
		/** Dispatches a touch of a given phase at a global position on a target. */
		public static function touch(target:DisplayObject, phase:String, globalX:Number, globalY:Number):void
		{
			var touch:Touch = new Touch(0);
			touch.target = target;
			touch.phase = phase;
			touch.globalX = globalX;
			touch.globalY = globalY;
			target.dispatchEvent(new TouchEvent(TouchEvent.TOUCH, Vector.<Touch>([touch])));
		}

		/** Dispatches a tap (beginning & end) at a global position on a target. */
		public static function tap(target:DisplayObject, globalX:Number, globalY:Number):void
		{
			touch(target, TouchPhase.BEGAN, globalX, globalY);
			touch(target, TouchPhase.ENDED, globalX, globalY);
		}

		/** Dispatches a drag from a global position to another on a target. */
		public static function drag(target:DisplayObject, fromX:Number, fromY:Number, toX:Number, toY:Number):void
		{
			touch(target, TouchPhase.BEGAN, fromX, fromY);
			touch(target, TouchPhase.MOVED, toX, toY);
			touch(target, TouchPhase.ENDED, toX, toY);
		}
	}
}
