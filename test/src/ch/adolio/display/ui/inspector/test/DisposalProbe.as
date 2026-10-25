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
	import starling.events.Event;

	/**
	 * Tells whether a display object was disposed.
	 *
	 * <p>Starling removes all the event listeners of a display object when disposing it: a watched object is disposed
	 * once its probe listener is gone.</p>
	 */
	public class DisposalProbe
	{
		private static const PROBE_EVENT_TYPE:String = "disposalProbe";

		public static function watch(object:DisplayObject):void
		{
			object.addEventListener(PROBE_EVENT_TYPE, onProbeEvent);
		}

		public static function isDisposed(object:DisplayObject):Boolean
		{
			return !object.hasEventListener(PROBE_EVENT_TYPE);
		}

		private static function onProbeEvent(e:Event):void
		{
			// never dispatched
		}
	}
}
