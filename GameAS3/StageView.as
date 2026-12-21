package {
    import flash.display.*;
    import flash.events.MouseEvent;
    import flash.geom.*;
    import flash.text.*;
    import flash.filters.ColorMatrixFilter;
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
        private var indicators:Array=[];
        private var idleSprites:Array=[];

        protected function clearStage():void {
            removeChildren();
            targets = {};
            layer = new Sprite();
            addChild(layer);
            inputLayer=new Sprite();
            addChild(inputLayer);
            tip = null;
            indicators=[];
            idleSprites=[];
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

        protected function skin(key:String,x:int,y:int,w:int,h:int):Bitmap {
            var b:Bitmap=photo("ui_"+key,x,y,w);
            b.height=h;
            return b;
        }

        protected function keycap(x:int,y:int,w:int,h:int,brass:Boolean):Bitmap {
            var b:Bitmap=skin("key",x,y,w,h);
            if (!brass) {
                b.filters=[new ColorMatrixFilter([
                    0.09,0.12,0.04,0,-14,
                    0.12,0.29,0.12,0,-4,
                    0.16,0.25,0.18,0,-1,
                    0,0,0,1,0
                ])];
            }
            return b;
        }

        protected function idle(sprite:Bitmap,amount:Number=2):void {
            idleSprites.push({b:sprite,top:sprite.y,bottom:sprite.y+sprite.height,depth:amount});
        }

        protected function animateView(now:int):void {
            for each(var led:Bitmap in indicators) {
                led.alpha=0.83+0.16*Math.sin(now/330+led.x*0.01);
            }
            for each(var pose:Object in idleSprites) {
                var rise:int=Math.round(pose.depth*(1+Math.sin(now/650+pose.b.x))/2);
                pose.b.y=pose.top-rise;
                pose.b.height=pose.bottom-pose.b.y;
            }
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
                if (desc) {
                    area.graphics.lineStyle(2,GOLD,0.84);
                    area.graphics.drawCircle(w/2,h/2,18);
                } else if (id!="look" && w<520) {
                    area.graphics.beginFill(GOLD,0.10);
                    area.graphics.drawRect(0,0,w,h);
                    area.graphics.endFill();
                }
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
            var face:Bitmap=keycap(x,y,w,h,primary);
            var caption:TextField=label(title,x,y+(h-30)/2-2,w,17,primary?INK:PAPER,true,"center");
            var target:Sprite=bind(id,x,y,w,h);
            target.addEventListener(MouseEvent.MOUSE_DOWN,function(e:MouseEvent):void {
                face.y=y+2;
                caption.y+=2;
            });
            target.addEventListener(MouseEvent.ROLL_OUT,function(e:MouseEvent):void {
                face.y=y;
                caption.y=y+(h-30)/2-2;
            });
        }

        protected function spot(id:String,desc:String,x:int,y:int,w:int,h:int):void {
            var lamp:Bitmap=skin("lamp",x+w/2-12,y+h/2-12,24,24);
            indicators.push(lamp);
            bind(id,x,y,w,h,desc);
        }

        protected function act(id:String):void {}
    }
}
