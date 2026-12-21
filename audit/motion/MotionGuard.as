package {
    import flash.display.*;
    import flash.geom.Point;
    import flash.events.*;
    import flash.utils.*;
    public class MotionGuard extends Investigation {
        private var route:Array;
        private var pulse:Timer;
        private var index:int=0;
        public function MotionGuard() {
            super();
            route="begin move takeTape insert play next visit hover_ask out_ask hover_stock stock hover_door out_door hover_ring out_ring".split(" ");
            setTimeout(startTest,1200);
        }
        private function startTest():void {
            pulse=new Timer(680);
            pulse.addEventListener(TimerEvent.TIMER,step);
            pulse.start();
        }
        private function step(e:TimerEvent):void {
            if(index==route.length){trace("FINISH",getTimer());pulse.stop();return;}
            var id:String=route[index++];
            trace("ACTION",index,getTimer(),id);
            if(id=="WAIT")return;
            if(id=="TIMEOUT") {pulse.stop();setTimeout(pulse.start,46200);return;}
            var hover:Boolean=id.indexOf("hover_")==0;
            var out:Boolean=id.indexOf("out_")==0;
            if(hover || out) id=id.split("_")[1];
            var obj:Sprite=targets[id] as Sprite;
            if(!obj) {trace("ERROR missing",id);pulse.stop();return;}
            var p:Point=obj.localToGlobal(new Point(obj.width/2,obj.height/2));
            var stack:Array=stage.getObjectsUnderPoint(p);
            var top:DisplayObject=stack.pop();
            while(top && !(top is Sprite)) top=top.parent;
            if(top!=obj) {trace("ERROR occluded",id,top);pulse.stop();return;}
            if(hover || out) {
                obj.dispatchEvent(new MouseEvent(hover?MouseEvent.ROLL_OVER:MouseEvent.ROLL_OUT));
                trace("TIP",tip.text);
                return;
            }
            obj.dispatchEvent(new MouseEvent(MouseEvent.CLICK,true,false,obj.width/2,obj.height/2));
            var accidental:String=id=="begin"?"move":id=="move"?"takeTape":id=="visit"?"ask":id=="stock"?"note":"";
            if(accidental) {
                var next:Sprite=targets[accidental] as Sprite;
                if(!next || !busy) {trace("ERROR guard missing",id);pulse.stop();return;}
                next.dispatchEvent(new MouseEvent(MouseEvent.CLICK,true,false));
                if(targets[accidental]!==next) {trace("ERROR click through",id);pulse.stop();return;}
                trace("BLOCKED",accidental);
            }
        }
    }
}
