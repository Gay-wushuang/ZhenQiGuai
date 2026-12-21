package {
    import flash.display.*;
    import flash.geom.Point;
    import flash.events.*;
    import flash.utils.*;
    public class Playback extends Investigation {
        private var route:Array;
        private var pulse:Timer;
        private var index:int=0;
        public function Playback() {
            super();
            var normal:String="help close begin door hover_move move takeTape insert play prev next visit ask close board finish board finish drawer WAIT WAIT WAIT restart ";
            var common:String="begin confirm move takeTape insertButton WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT seek3 face face seek12 shape next next shape next visit rewatch seek14 visit ask askFace askArm askShadow close stock hover_note out_note door note close photo close ring board read close shop street cat compare now_tree old_tree now_sign now_tree old_sign now_sign street warn shop board pair_ring pair_photo pair_family pair_family pair_photo pair_family stock door console touch touch stock door touch touch consoleBtn link ";
            var fast:String="begin confirm move takeTape insert play seek4 face seek12 shape seek14 shape visit ask askFace askShadow close stock note close photo close ring shop street compare old_tree now_tree old_sign now_sign street warn shop board pair_family pair_photo stock door touch touch console link ";
            route=(normal+common+"east west middle WAIT WAIT WAIT WAIT clean WAIT WAIT outside WAIT restart "+fast+"west WAIT coat WAIT WAIT WAIT restart "+fast+"TIMEOUT coat WAIT WAIT WAIT").split(" ");
            setTimeout(startTest,4000);
        }
        private function startTest():void {
            pulse=new Timer(820);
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
        }
    }
}
