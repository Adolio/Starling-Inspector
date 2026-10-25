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
	/**
	 * An object with members which cannot always be read or written.
	 */
	public class FailingObject
	{
		// member read & written normally
		public var plain:Number = 1;

		// state of the failing members
		public var areReadsFailing:Boolean = false;
		public var unstableValue:Number = 2;
		public var rejectingValue:Number = 5;

		/** Never readable. */
		public function get unreadable():Number
		{
			throw new Error("Unreadable member");
		}

		/** Readable until reads start failing. */
		public function get unstable():Number
		{
			if (areReadsFailing)
				throw new Error("Unstable member");

			return unstableValue;
		}

		/** Readable, never writable. */
		public function get rejecting():Number
		{
			return rejectingValue;
		}

		public function set rejecting(value:Number):void
		{
			throw new Error("Rejected value " + value);
		}
	}
}
