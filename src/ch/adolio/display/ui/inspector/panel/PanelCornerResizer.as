// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023-2026 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio.display.ui.inspector.panel
{
	import ch.adolio.display.shape.TriangleShape;
	import ch.adolio.display.ui.inspector.InspectorConfiguration;

	/**
	 * Resizer of a corner of a panel, moving both edges of the corner: its feedback is a triangle inside the panel, its
	 * right angle in the corner.
	 */
	public class PanelCornerResizer extends PanelResizer
	{
		/**
		 * Creates the resizer of a corner of a panel.
		 *
		 * @param side The corner of the panel: <code>TOP_LEFT</code>, <code>TOP_RIGHT</code>, <code>BOTTOM_LEFT</code>
		 *        or <code>BOTTOM_RIGHT</code>
		 */
		public function PanelCornerResizer(side:String)
		{
			super(side);

			// square grab area centered on the corner
			var grabSize:Number = InspectorConfiguration.PANEL_CORNER_RESIZER_GRAB_SIZE;
			_grabArea.x = -grabSize * 0.5;
			_grabArea.y = -grabSize * 0.5;
			_grabArea.width = grabSize;
			_grabArea.height = grabSize;

			// legs along the edges, toward the inside of the panel
			var size:Number = InspectorConfiguration.PANEL_CORNER_RESIZER_SIZE;
			var legX:Number = resizesLeft ? size : -size;
			var legY:Number = resizesTop ? size : -size;
			var feedbackTriangle:TriangleShape = new TriangleShape(0, 0, legX, 0, 0, legY, InspectorConfiguration.PANEL_RESIZER_COLOR);
			feedbackTriangle.alpha = InspectorConfiguration.PANEL_RESIZER_ALPHA;
			setFeedback(feedbackTriangle);
		}

		/** Places the resizer on its corner. */
		override public function setPanelSize(panelWidth:Number, panelHeight:Number):void
		{
			x = resizesLeft ? 0 : panelWidth;
			y = resizesTop ? 0 : panelHeight;
		}
	}
}
