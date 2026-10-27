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
	import ch.adolio.display.ui.inspector.InspectorConfiguration;
	import ch.adolio.display.ui.inspector.entry.ColorInspectorEntry;
	import ch.adolio.display.ui.inspector.panel.ColorSelectorPanel;
	import ch.adolio.display.ui.inspector.panel.InspectorPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import feathers.core.FeathersControl;
	import flash.geom.Point;
	import flash.geom.Rectangle;
	import starling.core.Starling;
	import starling.display.DisplayObject;
	import starling.display.DisplayObjectContainer;
	import starling.display.Sprite;
	import starling.events.Touch;
	import starling.events.TouchPhase;

	/**
	 * Placement of panels within the screen, dragging & resizing, in a layer which is moved & scaled.
	 */
	public class InspectorPanelPlacementTest implements ITest
	{
		private static const EPSILON:Number = 1;

		private var _layer:Sprite;
		private var _screen:Rectangle;

		public function execute():void
		{
			_layer = new Sprite();
			_layer.x = 100;
			_layer.y = 50;
			_layer.scale = 0.5;
			InspectorConfiguration.ROOT_LAYER.addChild(_layer);
			_screen = Starling.current.stage.getScreenBounds(_layer);

			try
			{
				testTopLeftLimits();
				testBottomRightLimits();
				testOversizedPanel();
				testDragging();
				testResizing();
				testTouchesElsewhere();
				testFreePanel();
				testPanelPlacedByContainer();
			}
			finally
			{
				_layer.removeFromParent(true);
			}

			testColorSelectorPlacement();
		}

		private function testTopLeftLimits():void
		{
			var panel:TestPanel = new TestPanel();
			panel.x = _screen.left - 500;
			panel.y = _screen.top - 500;

			// checked once on stage
			_layer.addChild(panel);
			Assert.equalsNumber(panel.x, _screen.left, EPSILON, "Panel moved to the left edge");
			Assert.equalsNumber(panel.y, _screen.top, EPSILON, "Panel moved to the top edge");
			panel.removeFromParent(true);
		}

		private function testBottomRightLimits():void
		{
			var panel:TestPanel = new TestPanel();
			_layer.addChild(panel);
			panel.width = 300;
			panel.height = 200;
			panel.x = _screen.right + 500;
			panel.y = _screen.bottom + 500;

			panel.checkScreenBounds();
			Assert.equalsNumber(panel.x, _screen.right - 300, EPSILON, "Panel moved to the right edge");
			Assert.equalsNumber(panel.y, _screen.bottom - 200, EPSILON, "Panel moved to the bottom edge");
			panel.removeFromParent(true);
		}

		private function testOversizedPanel():void
		{
			var panel:TestPanel = new TestPanel();
			_layer.addChild(panel);
			panel.width = _screen.width * 2;
			panel.height = _screen.height * 2;

			panel.checkScreenBounds();
			Assert.equalsNumber(panel.width, _screen.width, EPSILON, "Panel width reduced to the screen width");
			Assert.equalsNumber(panel.height, _screen.height, EPSILON, "Panel height reduced to the screen height");
			Assert.equalsNumber(panel.x, _screen.left, EPSILON, "Oversized panel at the left edge");
			Assert.equalsNumber(panel.y, _screen.top, EPSILON, "Oversized panel at the top edge");
			panel.removeFromParent(true);
		}

		private function testDragging():void
		{
			var panel:TestPanel = new TestPanel();
			_layer.addChild(panel);
			panel.width = 200;
			panel.height = 150;
			panel.x = _screen.left + 10;
			panel.y = _screen.top + 10;

			// a move on screen is scaled into the layer
			var grab:Point = panel.localToGlobal(new Point(5, 5));
			panel.dragHeader(grab.x, grab.y, grab.x + 40, grab.y + 20);
			Assert.equalsNumber(panel.x, _screen.left + 10 + 80, EPSILON, "Panel x after dragging");
			Assert.equalsNumber(panel.y, _screen.top + 10 + 40, EPSILON, "Panel y after dragging");
			panel.removeFromParent(true);
		}

		private function testResizing():void
		{
			var panel:TestPanel = new TestPanel();
			_layer.addChild(panel);
			panel.width = 200;
			panel.height = 150;
			panel.x = _screen.left + 10;
			panel.y = _screen.top + 10;

			// a move on screen is scaled into the layer
			var grab:Point = panel.localToGlobal(new Point(198, 148));
			panel.dragSizeGrabber(grab.x, grab.y, grab.x + 40, grab.y + 20);
			Assert.equalsNumber(panel.width, 200 + 80, EPSILON, "Panel width after resizing");
			Assert.equalsNumber(panel.height, 150 + 40, EPSILON, "Panel height after resizing");

			// limited by the screen
			grab = panel.localToGlobal(new Point(panel.width - 2, panel.height - 2));
			panel.dragSizeGrabber(grab.x, grab.y, grab.x + 5000, grab.y + 5000);
			Assert.equalsNumber(panel.width, _screen.right - panel.x, EPSILON, "Panel width limited by the screen");
			Assert.equalsNumber(panel.height, _screen.bottom - panel.y, EPSILON, "Panel height limited by the screen");
			panel.removeFromParent(true);
		}

		private function testTouchesElsewhere():void
		{
			var panel:TestPanel = new TestPanel();
			_layer.addChild(panel);
			panel.width = 200;
			panel.height = 150;
			panel.x = _screen.left + 10;
			panel.y = _screen.top + 10;

			// another finger moving elsewhere, first in the events
			var elsewhere:Sprite = new Sprite();
			var otherTouches:Vector.<Touch> = Vector.<Touch>([TouchSimulator.createTouch(1, elsewhere, TouchPhase.MOVED, 900, 700)]);

			// the touch on the header drives the dragging
			var grab:Point = panel.localToGlobal(new Point(5, 5));
			panel.dragHeader(grab.x, grab.y, grab.x + 40, grab.y + 20, otherTouches);
			Assert.equalsNumber(panel.x, _screen.left + 10 + 80, EPSILON, "Panel x after dragging along another touch");
			Assert.equalsNumber(panel.y, _screen.top + 10 + 40, EPSILON, "Panel y after dragging along another touch");

			// the touch on the size grabber drives the resizing
			grab = panel.localToGlobal(new Point(198, 148));
			panel.dragSizeGrabber(grab.x, grab.y, grab.x + 40, grab.y + 20, otherTouches);
			Assert.equalsNumber(panel.width, 200 + 80, EPSILON, "Panel width after resizing along another touch");
			Assert.equalsNumber(panel.height, 150 + 40, EPSILON, "Panel height after resizing along another touch");
			panel.removeFromParent(true);
		}

		private function testFreePanel():void
		{
			var panel:TestPanel = new TestPanel();
			panel.staysInScreenBounds = false;
			panel.x = _screen.left - 500;
			_layer.addChild(panel);
			Assert.equalsNumber(panel.x, _screen.left - 500, EPSILON, "Free panel not moved once on stage");

			panel.setupHeightFromContent();
			Assert.equalsNumber(panel.x, _screen.left - 500, EPSILON, "Free panel not moved by its height setup");
			panel.removeFromParent(true);
		}

		private function testPanelPlacedByContainer():void
		{
			var panel:TestPanel = new TestPanel();
			Assert.isTrue(panel.staysInScreenBounds, "Panel staying in the screen bounds by default");

			// a container placed for a narrower panel, positioned for the new one only once it is added
			var container:Sprite = new Sprite();
			container.x = _screen.right - 210;
			_layer.addChild(container);
			try
			{
				panel.width = 300;
				panel.height = 150;
				panel.staysInScreenBounds = false;
				container.addChild(panel);
				container.x = _screen.right - 310;
				Assert.equalsNumber(panel.x, 0, EPSILON, "Panel left where its container places it");
				Assert.isFalse(panel.staysInScreenBounds, "Panel free from the screen bounds");
			}
			finally
			{
				container.removeFromParent(true);
			}
		}

		private function testColorSelectorPlacement():void
		{
			var rootLayer:DisplayObjectContainer = InspectorConfiguration.ROOT_LAYER;
			var panel:InspectorPanel = new InspectorPanel();
			var entry:ColorInspectorEntry = new ColorInspectorEntry("Color", function():uint { return 0x123456; }, function(value:uint):void {});
			panel.addEntry(entry);
			rootLayer.y = 50;
			rootLayer.addChild(panel);

			try
			{
				// the color selector opens aside the panel, at the height of the touch
				var preview:DisplayObject = findPreview(entry);
				var touchPosition:Point = preview.localToGlobal(new Point(2, 2));
				TouchSimulator.touch(preview, TouchPhase.ENDED, touchPosition.x, touchPosition.y);

				var selector:ColorSelectorPanel = findChildOfType(rootLayer, ColorSelectorPanel) as ColorSelectorPanel;
				Assert.isNotNull(selector, "Color selector opened");
				Assert.equalsNumber(selector.x, panel.x + panel.width + InspectorConfiguration.COMPONENTS_PADDING, EPSILON, "Color selector aside the panel");
				Assert.equalsNumber(selector.y, rootLayer.globalToLocal(touchPosition).y, EPSILON, "Color selector at the height of the touch");
				selector.close();
			}
			finally
			{
				panel.removeFromParent(true);
				rootLayer.y = 0;
			}
		}

		private static function findPreview(entry:ColorInspectorEntry):DisplayObject
		{
			// the color preview is the only child which is not a Feathers component
			for (var i:int = 0; i < entry.numChildren; i++)
			{
				if (entry.getChildAt(i) is Sprite && !(entry.getChildAt(i) is FeathersControl))
					return entry.getChildAt(i);
			}

			throw new Error("No color preview.");
		}

		private static function findChildOfType(container:DisplayObjectContainer, type:Class):DisplayObject
		{
			for (var i:int = 0; i < container.numChildren; i++)
			{
				if (container.getChildAt(i) is type)
					return container.getChildAt(i);
			}

			return null;
		}
	}
}

import ch.adolio.display.ui.inspector.panel.InspectorPanel;
import ch.adolio.display.ui.inspector.test.TouchSimulator;
import starling.events.Touch;

/** Panel simulating the touches of the user on its header & size grabber. */
class TestPanel extends InspectorPanel
{
	public function dragHeader(fromX:Number, fromY:Number, toX:Number, toY:Number, otherTouches:Vector.<Touch> = null):void
	{
		TouchSimulator.drag(_headerBackground, fromX, fromY, toX, toY, otherTouches);
	}

	public function dragSizeGrabber(fromX:Number, fromY:Number, toX:Number, toY:Number, otherTouches:Vector.<Touch> = null):void
	{
		// the size grabber is the last child of the footer
		TouchSimulator.drag(_footer.getChildAt(_footer.numChildren - 1), fromX, fromY, toX, toY, otherTouches);
	}
}
