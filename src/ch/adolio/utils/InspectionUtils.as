// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023-2026 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio.utils
{
	import avmplus.getQualifiedClassName;
	import starling.display.DisplayObject;
	import starling.display.DisplayObjectContainer;

	/**
	 * Inspection utility class
	 */
	public class InspectionUtils
	{
		/** Returns a name for a given object. */
		public static function findObjectName(object:Object):String
		{
			var className:String = getQualifiedClassName(object);

			var classSplitIndex:int = className.indexOf("::");
			if (classSplitIndex != -1)
				className = className.substr(classSplitIndex + 2);

			if (object is DisplayObject)
			{
				var displayObject:DisplayObject = object as DisplayObject;
				if (!isNullOrEmpty(displayObject.name))
					return displayObject.name + " [" + className + "]";
			}

			return "[" + className + "]";
		}

		/** Checks if a string is `null` or empty. */
		[Inline]
		public static function isNullOrEmpty(str:String):Boolean
		{
			return str == null || str.length == 0;
		}

		/** Clamp value between min (inclusive) & max (inclusive). */
		[Inline]
		public static function clamp(value:Number, min:Number, max:Number):Number
		{
			return value > max ? max : value < min ? min : value;
		}

		/** Checks if a given display object is a child object of another. */
		public static function isChildOf(parent:DisplayObject, child:DisplayObject):Boolean
		{
			// is the parent a container?
			if (parent is DisplayObjectContainer)
			{
				var container:DisplayObjectContainer = parent as DisplayObjectContainer;
				for (var i:int = 0; i < container.numChildren; ++i)
				{
					var containerChild:DisplayObject = container.getChildAt(i);

					// check if the current child is found
					if (containerChild == child)
						return true;

					// recursively look for the child, if found stop the search
					if (isChildOf(containerChild, child))
						return true;
				}
			}

			return false;
		}

		/**
		 * Returns the text of a number rounded to a given count of decimals, without trailing zeros.
		 *
		 * @param value The number to format
		 * @param precision The count of decimals
		 */
		public static function formatNumber(value:Number, precision:int):String
		{
			var pow:Number = Math.pow(10, precision);
			return (Math.round(value * pow) / pow).toString();
		}

		/**
		 * Resizes a display object to the largest size within a given size, keeping its ratio. An object without width
		 * or height has no ratio to keep: it is left as it is.
		 *
		 * @param displayObject The display object to resize
		 * @param maxWidth The width not to exceed, <code>Number.POSITIVE_INFINITY</code> to only fit the height
		 * @param maxHeight The height not to exceed, <code>Number.POSITIVE_INFINITY</code> to only fit the width
		 */
		public static function fitTo(displayObject:DisplayObject, maxWidth:Number, maxHeight:Number):void
		{
			var ratio:Number = displayObject.width / displayObject.height;
			var maxRatio:Number = maxWidth / maxHeight;

			if (ratio > maxRatio)
				scaleToWidth(displayObject, maxWidth);
			else
				scaleToHeight(displayObject, maxHeight);
		}

		/**
		 * Resizes a display object to a given width, keeping its ratio. An object without width or height is left as it
		 * is.
		 *
		 * @param displayObject The display object to resize
		 * @param width The width to set
		 */
		public static function scaleToWidth(displayObject:DisplayObject, width:Number):void
		{
			if (!hasRatio(displayObject))
				return;

			var ratio:Number = displayObject.width / displayObject.height;
			displayObject.width = width;
			displayObject.height = width / ratio;
		}

		/**
		 * Resizes a display object to a given height, keeping its ratio. An object without width or height is left as it
		 * is.
		 *
		 * @param displayObject The display object to resize
		 * @param height The height to set
		 */
		public static function scaleToHeight(displayObject:DisplayObject, height:Number):void
		{
			if (!hasRatio(displayObject))
				return;

			var ratio:Number = displayObject.width / displayObject.height;
			displayObject.width = height * ratio;
			displayObject.height = height;
		}

		/** Returns whether a display object has a width & a height, so a ratio to keep. */
		private static function hasRatio(displayObject:DisplayObject):Boolean
		{
			return displayObject.width > 0 && displayObject.height > 0;
		}
	}
}