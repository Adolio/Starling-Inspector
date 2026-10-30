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
	import ch.adolio.display.ui.inspector.InspectorConfiguration;
	import starling.display.Quad;

	/**
	 * Resizer of an edge of a panel, grabbed between the corner resizers: its feedback is a strip inside the panel along
	 * the whole edge.
	 */
	public class PanelEdgeResizer extends PanelResizer
	{
		private var _feedbackStrip:Quad;

		/**
		 * Creates the resizer of an edge of a panel.
		 *
		 * @param side The edge of the panel: <code>TOP</code>, <code>BOTTOM</code>, <code>LEFT</code> or
		 *        <code>RIGHT</code>
		 */
		public function PanelEdgeResizer(side:String)
		{
			super(side);

			_feedbackStrip = new Quad(1, 1, InspectorConfiguration.PANEL_RESIZER_COLOR);
			_feedbackStrip.alpha = InspectorConfiguration.PANEL_RESIZER_ALPHA;
			setFeedback(_feedbackStrip);
		}

		/** Spans the edge: the grab area across the edge between the corner resizers, the feedback inside the panel. */
		override public function setPanelSize(panelWidth:Number, panelHeight:Number):void
		{
			var isHorizontal:Boolean = side == TOP || side == BOTTOM;
			var cornerGap:Number = InspectorConfiguration.PANEL_CORNER_RESIZER_GRAB_SIZE * 0.5;
			var edgeLength:Number = Math.max(isHorizontal ? panelWidth : panelHeight, 0);
			var length:Number = Math.max(edgeLength - cornerGap * 2, 0);
			var grabSize:Number = InspectorConfiguration.PANEL_EDGE_RESIZER_GRAB_SIZE;
			var feedbackSize:Number = InspectorConfiguration.PANEL_EDGE_RESIZER_SIZE;

			// along the edge, after the corner
			x = side == RIGHT ? panelWidth : (isHorizontal ? cornerGap : 0);
			y = side == BOTTOM ? panelHeight : (isHorizontal ? 0 : cornerGap);

			// across the edge
			_grabArea.x = isHorizontal ? 0 : -grabSize * 0.5;
			_grabArea.y = isHorizontal ? -grabSize * 0.5 : 0;
			_grabArea.width = isHorizontal ? length : grabSize;
			_grabArea.height = isHorizontal ? grabSize : length;

			// inside the panel, along the whole edge, corners included
			_feedbackStrip.x = isHorizontal ? -cornerGap : (side == RIGHT ? -feedbackSize : 0);
			_feedbackStrip.y = isHorizontal ? (side == BOTTOM ? -feedbackSize : 0) : -cornerGap;
			_feedbackStrip.width = isHorizontal ? edgeLength : feedbackSize;
			_feedbackStrip.height = isHorizontal ? feedbackSize : edgeLength;
		}
	}
}
