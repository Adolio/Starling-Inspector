// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023-2026 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio.display.ui.inspector
{
	import ch.adolio.display.ui.inspector.panel.InspectorPanel;

	/**
	 * An object providing its own inspector panel.
	 *
	 * <p>The library does not open these panels by itself: the interface is a convention for applications, which can
	 * show the panel of an object implementing it instead of, or along, the object inspector.</p>
	 */
	public interface IInspectable
	{
		/**
		 * Returns a panel inspecting this object. The caller owns the returned panel: it shows, closes & disposes it.
		 */
		function getInspector():InspectorPanel;
	}
}