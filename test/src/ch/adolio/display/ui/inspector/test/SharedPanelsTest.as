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
	import ch.adolio.display.ui.inspector.entry.SliderInspectorEntry;
	import ch.adolio.display.ui.inspector.panel.ColorSelectorPanel;
	import ch.adolio.display.ui.inspector.panel.ObjectInspectorPanel;
	import ch.adolio.display.ui.inspector.panel.SliderConfigPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import feathers.controls.Button;
	import feathers.core.FeathersControl;
	import flash.geom.Point;
	import starling.display.DisplayObject;
	import starling.display.DisplayObjectContainer;
	import starling.display.Sprite;
	import starling.events.Event;
	import starling.events.TouchPhase;

	/**
	 * Panels shared by all the inspectors, disposed to follow a new configuration.
	 */
	public class SharedPanelsTest implements ITest
	{
		public function execute():void
		{
			try
			{
				testObjectInspector();
				testColorSelector();
				testSliderConfigPanel();
			}
			finally
			{
				// the next tests get new shared panels
				InspectorConfiguration.disposeSharedPanels();
			}
		}

		private function testObjectInspector():void
		{
			var inspector:ObjectInspectorPanel = ObjectInspectorPanel.instance;
			inspector.object = new Sprite();
			Assert.isNotNull(inspector.parent, "Object inspector shown");

			// disposed & removed, a new one created at the next use
			InspectorConfiguration.disposeSharedPanels();
			Assert.isTrue(inspector.isDisposed, "Object inspector disposed");
			Assert.isNull(inspector.parent, "Object inspector removed");
			Assert.isTrue(ObjectInspectorPanel.instance != inspector, "New object inspector");
		}

		private function testColorSelector():void
		{
			var entry:ColorInspectorEntry = new ColorInspectorEntry("Color", function():uint { return 0x123456; }, function(value:uint):void {});
			InspectorConfiguration.ROOT_LAYER.addChild(entry);
			try
			{
				var selector:ColorSelectorPanel = openColorSelector(entry);
				Assert.isNotNull(selector, "Color selector opened");

				InspectorConfiguration.disposeSharedPanels();
				Assert.isTrue(selector.isDisposed, "Color selector disposed");
				Assert.isNull(selector.parent, "Color selector removed");

				var newSelector:ColorSelectorPanel = openColorSelector(entry);
				Assert.isTrue(newSelector != null && newSelector != selector, "New color selector opened");
				Assert.isFalse(newSelector.isDisposed, "New color selector usable");
				newSelector.close();
			}
			finally
			{
				entry.removeFromParent(true);
			}
		}

		private function testSliderConfigPanel():void
		{
			var entry:SliderInspectorEntry = new SliderInspectorEntry("Slider", function():Number { return 0.5; }, function(value:Number):void {}, 0, 1, 0.1, true);
			InspectorConfiguration.ROOT_LAYER.addChild(entry);
			try
			{
				var configPanel:SliderConfigPanel = openConfigPanel(entry);
				Assert.isNotNull(configPanel, "Configuration panel opened");

				InspectorConfiguration.disposeSharedPanels();
				Assert.isTrue(configPanel.isDisposed, "Configuration panel disposed");
				Assert.isNull(configPanel.parent, "Configuration panel removed");

				var newConfigPanel:SliderConfigPanel = openConfigPanel(entry);
				Assert.isTrue(newConfigPanel != null && newConfigPanel != configPanel, "New configuration panel opened");
				Assert.isFalse(newConfigPanel.isDisposed, "New configuration panel usable");
				newConfigPanel.close();
			}
			finally
			{
				entry.removeFromParent(true);
			}
		}

		private static function openColorSelector(entry:ColorInspectorEntry):ColorSelectorPanel
		{
			// the color preview is the only child which is not a Feathers component
			var preview:DisplayObject = findChild(entry, function(child:DisplayObject):Boolean { return child is Sprite && !(child is FeathersControl); });
			var touchPosition:Point = preview.localToGlobal(new Point(2, 2));
			TouchSimulator.touch(preview, TouchPhase.ENDED, touchPosition.x, touchPosition.y);
			return findChild(InspectorConfiguration.ROOT_LAYER, function(child:DisplayObject):Boolean { return child is ColorSelectorPanel; }) as ColorSelectorPanel;
		}

		private static function openConfigPanel(entry:SliderInspectorEntry):SliderConfigPanel
		{
			(findChild(entry, function(child:DisplayObject):Boolean { return child is Button && (child as Button).label == "c"; }) as Button).dispatchEventWith(Event.TRIGGERED);
			return findChild(InspectorConfiguration.ROOT_LAYER, function(child:DisplayObject):Boolean { return child is SliderConfigPanel; }) as SliderConfigPanel;
		}

		private static function findChild(container:DisplayObjectContainer, predicate:Function):DisplayObject
		{
			for (var i:int = 0; i < container.numChildren; i++)
			{
				if (predicate(container.getChildAt(i)))
					return container.getChildAt(i);
			}

			return null;
		}
	}
}
