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
	import ch.adolio.display.ui.inspector.panel.DisplayListInspectorPanel;
	import ch.adolio.display.ui.inspector.panel.ObjectInspectorPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import flash.geom.Rectangle;
	import starling.core.Starling;
	import starling.display.Quad;
	import starling.display.Sprite;

	public class DisplayListInspectorPanelTest implements ITest
	{
		// scene
		private var _scene:Sprite;
		private var _container:Sprite;
		private var _nestedQuad:Quad;
		private var _quad:Quad;

		public function execute():void
		{
			createScene();
			try
			{
				testTreeWithRoot();
				testTreeWithoutRoot();
				testSelectionBeforeStage();
				testHeightFromContent();
				testTreeStyle();
			}
			finally
			{
				ObjectInspectorPanel.instance.close();
				_scene.removeFromParent(true);
			}
		}

		private function testTreeStyle():void
		{
			var styleName:String = InspectorConfiguration.STYLE_NAME_TREE;
			Assert.isTrue(styleName == "", "Tree of the default style by default: " + styleName);

			// the tree gets the configured style name, for the theme to style it & its items
			InspectorConfiguration.STYLE_NAME_TREE = "custom-tree";
			var panel:TestDisplayListPanel = new TestDisplayListPanel(_scene, true);
			try
			{
				Assert.isTrue(panel.tree.styleNameList.contains("custom-tree"), "Tree style name: " + panel.tree.styleNameList.value);
			}
			finally
			{
				panel.dispose();
				InspectorConfiguration.STYLE_NAME_TREE = styleName;
			}
		}

		private function testHeightFromContent():void
		{
			var screen:Rectangle = Starling.current.stage.getScreenBounds(InspectorConfiguration.ROOT_LAYER);

			// a small tree is shown entirely
			var panel:TestDisplayListPanel = new TestDisplayListPanel(_scene, false);
			InspectorConfiguration.ROOT_LAYER.addChild(panel);
			try
			{
				panel.tree.validate();
				Assert.isTrue(panel.body.height >= panel.tree.height, "Body as tall as the tree: " + panel.body.height + " for " + panel.tree.height);
				Assert.isTrue(panel.height < screen.height, "Small tree within the screen: " + panel.height);
			}
			finally
			{
				panel.removeFromParent(true);
			}

			// a large tree is limited by the screen
			var largeScene:Sprite = new Sprite();
			for (var i:int = 0; i < 200; i++)
				largeScene.addChild(new Quad(1, 1));

			var largePanel:TestDisplayListPanel = new TestDisplayListPanel(largeScene, false);
			InspectorConfiguration.ROOT_LAYER.addChild(largePanel);
			try
			{
				Assert.equalsNumber(largePanel.height, screen.height, 1, "Large tree limited to the screen height");
			}
			finally
			{
				largePanel.removeFromParent(true);
				largeScene.dispose();
			}
		}

		private function createScene():void
		{
			_scene = new Sprite();
			_scene.name = "scene";

			_container = new Sprite();
			_container.name = "container";
			_scene.addChild(_container);

			_nestedQuad = new Quad(10, 10);
			_nestedQuad.name = "nested quad";
			_container.addChild(_nestedQuad);

			_quad = new Quad(10, 10);
			_quad.name = "quad";
			_scene.addChild(_quad);

			InspectorConfiguration.ROOT_LAYER.parent.addChildAt(_scene, 0);
		}

		private function testTreeWithRoot():void
		{
			var panel:TestDisplayListPanel = new TestDisplayListPanel(_scene, true);
			try
			{
				Assert.isTrue(panel.title == "Display List Explorer", "Title: " + panel.title);

				// tree items
				var rootItem:Object = panel.findItemOfObject(_scene);
				Assert.isNotNull(rootItem, "Root item");
				Assert.isNull(rootItem.parent, "Root item without parent");
				Assert.isTrue(rootItem.text == "scene [Sprite]", "Root item text: " + rootItem.text);

				var nestedItem:Object = panel.findItemOfObject(_nestedQuad);
				Assert.isNotNull(nestedItem, "Nested item");
				Assert.isTrue(nestedItem.parent.displayObject == _container, "Nested item parent");
				Assert.isTrue(nestedItem.parent.parent == rootItem, "Nested item grand parent");
				Assert.isNotNull(panel.findItemOfObject(_quad), "Item of the second child");

				// ignore list applied on refresh
				panel.ignoreList.push(_quad);
				panel.updateEntries();
				Assert.isNull(panel.findItemOfObject(_quad), "Ignored object");
				Assert.isNotNull(panel.findItemOfObject(_nestedQuad), "Other objects kept");

				// selection inspects the object once the panel is on stage
				InspectorConfiguration.ROOT_LAYER.addChild(panel);
				panel.selectObject(_nestedQuad);
				Assert.isTrue(ObjectInspectorPanel.instance.object == _nestedQuad, "Selected object inspected");

				// a refresh keeps the selection & the inspection, navigation included
				var style:Object = _nestedQuad.style;
				ObjectInspectorPanel.instance.inspect(style, false, true);
				panel.updateEntries();
				Assert.isTrue(panel.tree.selectedItem.displayObject == _nestedQuad, "Selection kept after a refresh");
				Assert.isTrue(ObjectInspectorPanel.instance.object == style, "Inspection kept after a refresh");

				// deselection closes the object inspector
				panel.tree.selectedItem = null;
				Assert.isNull(ObjectInspectorPanel.instance.object, "No object inspected after deselection");
				Assert.isNull(ObjectInspectorPanel.instance.parent, "Object inspector hidden after deselection");
			}
			finally
			{
				panel.removeFromParent(true);
			}
		}

		private function testSelectionBeforeStage():void
		{
			ObjectInspectorPanel.instance.close();
			var panel:DisplayListInspectorPanel = new DisplayListInspectorPanel(_scene, true);
			try
			{
				// a selection made before the panel is shown inspects the object
				panel.selectObject(_quad);
				Assert.isTrue(ObjectInspectorPanel.instance.object == _quad, "Object selected before stage addition inspected");
			}
			finally
			{
				ObjectInspectorPanel.instance.close();
				panel.dispose();
			}
		}

		private function testTreeWithoutRoot():void
		{
			var panel:DisplayListInspectorPanel = new DisplayListInspectorPanel(_scene, false);
			try
			{
				Assert.isNull(panel.findItemOfObject(_scene), "Root excluded");

				var containerItem:Object = panel.findItemOfObject(_container);
				Assert.isNotNull(containerItem, "Children of the root as top items");
				Assert.isNull(containerItem.parent, "Top item without parent");
				Assert.isNotNull(panel.findItemOfObject(_nestedQuad), "Nested item");
			}
			finally
			{
				panel.dispose();
			}
		}
	}
}

import ch.adolio.display.ui.inspector.panel.DisplayListInspectorPanel;
import feathers.controls.Tree;
import starling.display.DisplayObjectContainer;

/** Display list panel exposing its tree to select items. */
class TestDisplayListPanel extends DisplayListInspectorPanel
{
	public function TestDisplayListPanel(root:DisplayObjectContainer, includeRoot:Boolean)
	{
		super(root, includeRoot);
	}

	public function get tree():Tree
	{
		return _tree;
	}
}
