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
	 *
	 * <p>Other touches can be given to be part of the same events (listed first), as Starling does for the touches of
	 * other fingers or of a hovering mouse elsewhere.</p>
	 */
	public class TouchSimulator
	{
		/** Creates a touch of a given phase at a global position on a target. */
		public static function createTouch(id:int, target:DisplayObject, phase:String, globalX:Number, globalY:Number, tapCount:int = 0):Touch
		{
			var touch:Touch = new Touch(id);
			touch.target = target;
			touch.phase = phase;
			touch.globalX = globalX;
			touch.globalY = globalY;
			touch.tapCount = tapCount;
			return touch;
		}

		/** Dispatches a touch of a given phase at a global position on a target. */
		public static function touch(target:DisplayObject, phase:String, globalX:Number, globalY:Number, otherTouches:Vector.<Touch> = null, tapCount:int = 0):void
		{
			var touches:Vector.<Touch> = otherTouches ? otherTouches.concat() : new Vector.<Touch>();
			touches.push(createTouch(0, target, phase, globalX, globalY, tapCount));
			target.dispatchEvent(new TouchEvent(TouchEvent.TOUCH, touches));
		}

		/** Dispatches a tap (beginning & end) at a global position on a target, being the n-th tap of a series. */
		public static function tap(target:DisplayObject, globalX:Number, globalY:Number, otherTouches:Vector.<Touch> = null, tapCount:int = 1):void
		{
			touch(target, TouchPhase.BEGAN, globalX, globalY, otherTouches, tapCount);
			touch(target, TouchPhase.ENDED, globalX, globalY, otherTouches, tapCount);
		}

		/** Dispatches a drag from a global position to another on a target. */
		public static function drag(target:DisplayObject, fromX:Number, fromY:Number, toX:Number, toY:Number, otherTouches:Vector.<Touch> = null):void
		{
			touch(target, TouchPhase.BEGAN, fromX, fromY, otherTouches);
			touch(target, TouchPhase.MOVED, toX, toY, otherTouches);
			touch(target, TouchPhase.ENDED, toX, toY, otherTouches);
		}
	}
}
