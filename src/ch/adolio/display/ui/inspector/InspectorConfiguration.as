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
	import ch.adolio.display.ui.inspector.entry.ColorInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.SliderInspectorEntry;
	import ch.adolio.display.ui.inspector.panel.ObjectInspectorPanel;
	import starling.display.DisplayObjectContainer;

	/**
	 * Configuration of the inspector: layer, style names, colors & sizes of the panels & entries.
	 *
	 * <p>Panels & entries read the configuration when they are created: set it before using any panel, or dispose the
	 * shared panels after changing it (see <code>disposeSharedPanels</code>).</p>
	 */
	public class InspectorConfiguration
	{
		//----------------------------------------------------------------------
		//-- Library
		//----------------------------------------------------------------------

		/** Version of the library. */
		public static const VERSION:String = "0.1";

		//----------------------------------------------------------------------
		//-- Root layer
		//----------------------------------------------------------------------

		/** Layer showing the panels opened by the inspector itself, to set before using any panel. */
		public static var ROOT_LAYER:DisplayObjectContainer;

		//----------------------------------------------------------------------
		//-- Style names
		//----------------------------------------------------------------------

		/** Style name of the panel title labels, empty for the default style of the theme. */
		public static var STYLE_NAME_LABEL_PANEL_TITLE:String = "";

		/** Style name of the separator title labels. */
		public static var STYLE_NAME_LABEL_SEPARATOR_TITLE:String = "";

		/** Style name of the entry title labels. */
		public static var STYLE_NAME_LABEL_ENTRY_TITLE:String = "";

		/** Style name of the value labels: label entries & texture list items. */
		public static var STYLE_NAME_LABEL_ENTRY_VALUE:String = "";

		/** Style name of the text inputs: text, slider & color entries, & the texture search. */
		public static var STYLE_NAME_TEXT_INPUT:String = "";

		/** Style name of the text areas of the text area entries. */
		public static var STYLE_NAME_TEXT_AREA:String = "";

		/** Style name of the sliders of the slider entries. */
		public static var STYLE_NAME_SLIDER:String = "";

		/** Style name of the buttons of the entries & of the texture picker. */
		public static var STYLE_NAME_BUTTON:String = "";

		/** Style name of the picker lists of the picker list entries, styling their items through the theme. */
		public static var STYLE_NAME_PICKER_LIST:String = "";

		/** Style name of the display list tree, styling its items through <code>customItemRendererStyleName</code>. */
		public static var STYLE_NAME_TREE:String = "";

		/** Style name of the check boxes of the check entries. */
		public static var STYLE_NAME_CHECK:String = "";

		/** Style name of the toggle switches of the toggle switch entries. */
		public static var STYLE_NAME_TOGGLE_SWITCH:String = "";

		/** Custom style name of the tabs of the tab panels. */
		public static var STYLE_NAME_TAB_TOGGLE_BUTTON:String = "";

		/** Style name of the refresh buttons of the panels. */
		public static var STYLE_NAME_PANEL_REFRESH_BUTTON:String = "";

		/** Style name of the back button of the object inspector. */
		public static var STYLE_NAME_PANEL_BACK_BUTTON:String = "";

		/** Style name of the close buttons of the panels. */
		public static var STYLE_NAME_PANEL_CLOSE_BUTTON:String = "";

		//----------------------------------------------------------------------
		//-- Colors
		//----------------------------------------------------------------------

		/** Color of the panel headers. */
		public static var COLOR_PANEL_HEADER_BACKGROUND_COLOR:uint = 0x222222;

		/** Alpha of the panel headers, from 0 to 1. */
		public static var COLOR_PANEL_HEADER_BACKGROUND_ALPHA:Number = 0.9;

		/** Color of the panel footers. */
		public static var COLOR_PANEL_FOOTER_BACKGROUND_COLOR:uint = 0x444444;

		/** Alpha of the panel footers, from 0 to 1. */
		public static var COLOR_PANEL_FOOTER_BACKGROUND_ALPHA:Number = 0.9;

		/** Color of the panel bodies, behind the entries. */
		public static var COLOR_PANEL_BODY_BACKGROUND_COLOR:uint = 0xffffff;

		/** Alpha of the panel bodies, from 0 to 1. */
		public static var COLOR_PANEL_BODY_BACKGROUND_ALPHA:Number = 0.9;

		/** Color of the selected texture list items. */
		public static var COLOR_BACKGROUND_HIGHLIGHT:uint = 0xBAD1DF;

		/** Color behind the tabs of the tab panels. */
		public static var COLOR_TAB_BAR_BACKGROUND_COLOR:uint = 0xaaaaaa;

		/** Color of the texture list items, when not selected. */
		public static var COLOR_TEXTURE_LIST_ITEM_BACKGROUND_COLOR:uint = 0xdddddd;

		/** Color behind the texture information of the texture preview panels. */
		public static var COLOR_TEXTURE_PREVIEW_INFO_BACKGROUND_COLOR:uint = 0xffffff;

		/** Alpha behind the texture information of the texture preview panels, from 0 to 1. */
		public static var COLOR_TEXTURE_PREVIEW_INFO_BACKGROUND_ALPHA:Number = 0.6;

		//----------------------------------------------------------------------
		//-- Inspection overlay
		//----------------------------------------------------------------------

		/** Color of the overlay showing the bounds of the inspected display object. */
		public static var INSPECTED_OBJECT_BOUNDS_BODY_COLOR:uint = 0x0000ff;

		/** Alpha of the overlay showing the bounds of the inspected display object, from 0 to 1. */
		public static var INSPECTED_OBJECT_BOUNDS_BODY_ALPHA:Number = 0.1;

		/** Color of the border of the bounds overlay. */
		public static var INSPECTED_OBJECT_BOUNDS_BORDER_COLOR:uint = 0x0000ff;

		/** Alpha of the border of the bounds overlay, from 0 to 1. */
		public static var INSPECTED_OBJECT_BOUNDS_BORDER_ALPHA:Number = 0.5;

		/** Size of the border of the bounds overlay, in pixels of the root layer. */
		public static var INSPECTED_OBJECT_BOUNDS_BORDER_SIZE:Number = 0.6;

		//----------------------------------------------------------------------
		//-- Panels
		//----------------------------------------------------------------------

		/** Minimum height of the panel headers, in pixels. */
		public static var PANEL_HEADER_MIN_HEIGHT:Number = 20;

		/** Height of the panel footers, in pixels. */
		public static var PANEL_FOOTER_HEIGHT:Number = 20;

		/** Color of the edge & corner resizers of the resizeable panels, shown while hovered or dragged. */
		public static var PANEL_RESIZER_COLOR:uint = 0x0077b6;

		/** Alpha of the edge & corner resizers, from 0 to 1. */
		public static var PANEL_RESIZER_ALPHA:Number = 0.4;

		/** Thickness of the edge resizers shown, inside the panel edge, in pixels. */
		public static var PANEL_EDGE_RESIZER_SIZE:Number = 2;

		/** Thickness of the area grabbing an edge resizer, centered on the panel edge, in pixels. */
		public static var PANEL_EDGE_RESIZER_GRAB_SIZE:Number = 8;

		/** Size of the triangle shown by the corner resizers, inside the panel corner, in pixels. */
		public static var PANEL_CORNER_RESIZER_SIZE:Number = 12;

		/** Size of the square area grabbing a corner resizer, centered on the panel corner, in pixels. */
		public static var PANEL_CORNER_RESIZER_GRAB_SIZE:Number = 16;

		/** Width of the new panels, in pixels. */
		public static var PANEL_DEFAULT_WIDTH:Number = 300;

		/** Height of the new panels, in pixels, <code>NaN</code> for a height following the entries until one is set. */
		public static var PANEL_DEFAULT_HEIGHT:Number = NaN;

		/** Minimum width of the panels, in pixels. */
		public static var PANEL_MIN_WIDTH:Number = 64;

		/** Minimum height of the panels, in pixels. */
		public static var PANEL_MIN_HEIGHT:Number = 64;

		/** Maximum width of the panel close buttons, in pixels. */
		public static var PANEL_CLOSE_BUTTON_MAX_WIDTH:Number = 24;

		//----------------------------------------------------------------------
		//-- Entries
		//----------------------------------------------------------------------

		/** Width of the entry titles, as a ratio of the entry width without paddings. */
		public static var ENTRY_TITLE_WIDTH_RATIO:Number = 0.35;

		/** Maximum width of the entry titles, in pixels. */
		public static var ENTRY_TITLE_MAX_WIDTH:Number = 200;

		/** Height of the entries, in pixels, <code>NaN</code> for the height of their components. */
		public static var ENTRY_PREFERRED_HEIGHT:Number = NaN;

		/** Padding on the left of the entries, in pixels. */
		public static var ENTRY_PADDING_LEFT:Number = 8;

		/** Padding on the right of the entries, in pixels. */
		public static var ENTRY_PADDING_RIGHT:Number = 8;

		/** Gap between the components of the entries & between the entries of a body, in pixels. */
		public static var COMPONENTS_PADDING:Number = 8;

		/** Width of the slider of the slider entries, as a ratio of the width left by the title. */
		public static var SLIDER_ENTRY_SLIDER_INPUT_WIDTH_RATIO:Number = 0.6;

		/** Minimum width of the text input of the slider entries, in pixels, <code>NaN</code> for none. */
		public static var SLIDER_ENTRY_TEXT_INPUT_MIN_WIDTH:Number = 64;

		/** Maximum width of the text input of the slider entries, in pixels, <code>NaN</code> for none. */
		public static var SLIDER_ENTRY_TEXT_INPUT_MAX_WIDTH:Number = 96;

		/** Size of the texture preview of the texture entries, & height of these entries, in pixels. */
		public static var TEXTURE_ENTRY_PREVIEW_SIZE:Number = 24;

		//----------------------------------------------------------------------
		//-- Assets
		//----------------------------------------------------------------------

		/** Minimum scale of the imported textures. */
		public static var TEXTURE_IMPORT_SCALE_MIN:Number = 1;

		/** Maximum scale of the imported textures. */
		public static var TEXTURE_IMPORT_SCALE_MAX:Number = 4;

		/** Step of the scale of the imported textures. */
		public static var TEXTURE_IMPORT_SCALE_STEP:Number = 1;

		/** Scale proposed for the imported textures. */
		public static var TEXTURE_IMPORT_SCALE_DEFAULT:Number = 1;

		/** Size of the items of the texture picker, in pixels. */
		public static var TEXTURE_LIST_ITEM_SIZE:Number = 144;

		/** Largest side of the texture preview in the items of the texture picker, in pixels. */
		public static var TEXTURE_LIST_ITEM_PREVIEW_SIZE:Number = 96;

		/** Padding around the texture information of the texture preview panels, in pixels. */
		public static var TEXTURE_PREVIEW_INFO_PADDING:Number = 4;

		//----------------------------------------------------------------------
		//-- Shared panels
		//----------------------------------------------------------------------

		/**
		 * Disposes the panels shared by all the inspectors (the object inspector, the color selector & the slider
		 * configuration panel), so that the next ones are created with the current configuration.
		 *
		 * <p>Panels read the configuration (root layer, style names, sizes & colors) when created, and the shared ones
		 * are kept once created: call this method after changing the configuration once panels were used.</p>
		 */
		public static function disposeSharedPanels():void
		{
			ObjectInspectorPanel.disposeInstance();
			ColorInspectorEntry.disposeColorSelector();
			SliderInspectorEntry.disposeConfigPanel();
		}
	}
}
