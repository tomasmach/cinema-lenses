flash.external.ExternalInterface.addCallback("callMovie", null, function(name, args)
{
   return _root[name].apply(_root, args);
});
flash.external.ExternalInterface.addCallback("readMovie", null, function(path)
{
   return eval(path);
});
_root.cry_onResize(1920, 1080, 1920, 1080);
function whereIs(index)
{
   var bar = MenuManagerArray[0][index].valueBar;
   var from = {x:0, y:0};
   var to = {x:bar.mask._width, y:0};
   bar.localToGlobal(from);
   bar.localToGlobal(to);
   var box = bar.getBounds(_root);
   return "{\"x\":" + from.x + ",\"w\":" + (to.x - from.x) + ",\"y\":" + (box.yMin + box.yMax) / 2 + "}";
}
flash.external.ExternalInterface.addCallback("writeMovie", null, function(path, value)
{
   set(path, value);
   return eval(path);
});
