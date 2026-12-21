package {
    import flash.display.*;
    import flash.events.MouseEvent;
    import flash.geom.*;
    import flash.text.*;
    import flash.utils.getDefinitionByName;

    public class StageView extends MovieClip {
        protected static const INK:uint = 0x09191D;
        protected static const PAPER:uint = 0xFFF1D5;
        protected static const GOLD:uint = 0xFFBF68;
        protected static const MINT:uint = 0x82DACE;
        protected static const FAINT:uint = 0xADBFBD;
        private var cache:Object = {};
        protected var targets:Object = {};
        protected var layer:Sprite;
        protected var inputLayer:Sprite;
        protected var tip:TextField;

        protected function clearStage():void {
            removeChildren();
            targets = {};
            layer = new Sprite();
            addChild(layer);
            inputLayer=new Sprite();
            addChild(inputLayer);
            tip = null;
        }

        protected function rect(x:Number,y:Number,w:Number,h:Number,c:uint=INK,a:Number=1):Shape {
            var s:Shape = new Shape();
            s.graphics.beginFill(c,a);
            s.graphics.drawRect(0,0,w,h);
            s.graphics.endFill();
            s.x=x;
            s.y=y;
            layer.addChild(s);
            return s;
        }

        protected function shade(x:int,y:int,w:int,h:int,angle:Number,strength:Number):void {
            var s:Shape=new Shape();
            var m:Matrix=new Matrix();
            m.createGradientBox(w,h,angle,x,y);
            s.graphics.beginGradientFill("linear",[0x061318,0x061318],[strength,0],[0,255],m);
            s.graphics.drawRect(x,y,w,h);
            s.graphics.endFill();
            layer.addChild(s);
        }

        protected function label(value:String,x:int,y:int,w:int,size:int=20,col:uint=PAPER,
                                 bold:Boolean=false,align:String="left",h:int=0):TextField {
            var t:TextField=new TextField();
            var fmt:TextFormat=new TextFormat("Microsoft YaHei",size,col,bold);
            fmt.align=align;
            fmt.leading=5;
            t.defaultTextFormat=fmt;
            t.selectable=t.mouseEnabled=false;
            t.multiline=t.wordWrap=h>0;
            t.width=w;
            t.height=h>0?h:size*1.6+8;
            t.x=x;
            t.y=y;
            t.text=value;
            layer.addChild(t);
            return t;
        }

        protected function bitmapDataFor(key:String):BitmapData {
            if (!cache[key]) {
                var type:Class=getDefinitionByName("Pic_"+key) as Class;
                cache[key]=new type(0,0);
            }
            return cache[key];
        }

        protected function photo(key:String,x:Number=0,y:Number=0,w:Number=1280):Bitmap {
            var b:Bitmap=new Bitmap(bitmapDataFor(key),"always",false);
            b.scaleX=b.scaleY=w/b.bitmapData.width;
            b.x=Math.round(x);
            b.y=Math.round(y);
            layer.addChild(b);
            return b;
        }

        protected function scene(id:String):void {
            photo("scene_"+id);
        }

        // Register at the centre of the visible bottom edge, ignoring transparent padding.
        protected function place(key:String,cx:Number,feet:Number,h:Number,shadow:Boolean=false):Bitmap {
            var data:BitmapData=bitmapDataFor(key);
            var bounds:Rectangle=data.getColorBoundsRect(0xFF000000,0,false);
            var ratio:Number=h/bounds.height;
            if (shadow) {
                var s:Shape=new Shape();
                var radius:Number=bounds.width*ratio*0.58;
                s.graphics.beginFill(0x130E0C,0.4);
                s.graphics.drawEllipse(cx-radius,feet-5,radius*2,11);
                layer.addChild(s);
            }
            return photo(key,cx-(bounds.x+bounds.width/2)*ratio,feet-bounds.bottom*ratio,data.width*ratio);
        }

        protected function bind(id:String,x:int,y:int,w:int,h:int,desc:String=""):Sprite {
            var area:Sprite=new Sprite();
            area.name=id;
            area.graphics.beginFill(0,0);
            area.graphics.drawRect(0,0,w,h);
            area.graphics.endFill();
            area.x=x;
            area.y=y;
            area.buttonMode=true;
            area.mouseChildren=false;
            inputLayer.addChild(area);
            targets[id]=area;
            area.addEventListener(MouseEvent.CLICK,function(e:MouseEvent):void {
                if (targets[id]===area) act(id);
            });
            area.addEventListener(MouseEvent.ROLL_OVER,function(e:MouseEvent):void {
                area.graphics.beginFill(GOLD,0.12);
                area.graphics.drawRect(0,0,w,h);
                area.graphics.endFill();
                if (tip && desc) tip.text=desc;
            });
            area.addEventListener(MouseEvent.ROLL_OUT,function(e:MouseEvent):void {
                area.graphics.clear();
                area.graphics.beginFill(0,0);
                area.graphics.drawRect(0,0,w,h);
                area.graphics.endFill();
                if (tip) tip.text="";
            });
            return area;
        }

        protected function button(id:String,title:String,x:int,y:int,w:int,primary:Boolean=false,h:int=46):void {
            rect(x,y,w,h,primary?GOLD:0x132C31,0.98);
            rect(x,y+h-2,w,2,primary?0xC47840:0x50757A);
            label(title,x,y+(h-30)/2-1,w,18,primary?INK:PAPER,primary,"center");
            bind(id,x,y,w,h);
        }

        protected function spot(id:String,desc:String,x:int,y:int,w:int,h:int):void {
            var ring:Shape=new Shape();
            ring.graphics.lineStyle(2,GOLD);
            ring.graphics.beginFill(INK,0.83);
            ring.graphics.drawCircle(0,0,10);
            ring.graphics.endFill();
            ring.graphics.beginFill(GOLD);
            ring.graphics.drawCircle(0,0,3);
            ring.x=x+w/2;
            ring.y=y+h/2;
            layer.addChild(ring);
            bind(id,x,y,w,h,desc);
        }

        protected function act(id:String):void {}
    }
}
