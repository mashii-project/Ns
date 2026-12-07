package bitemycode.security
{
   import flash.utils.Proxy;
   import flash.utils.flash_proxy;
   
   use namespace flash_proxy;
   
   public dynamic class Obfuscated extends Proxy
   {
      
      private var _multiples:Object = {};
      
      private var _additives:Object = {};
      
      private var _subtractives:Object = {};
      
      private var _values:Object = {};
      
      public function Obfuscated()
      {
         super();
      }
      
      override flash_proxy function hasProperty(param1:*) : Boolean
      {
         return this._hasProperty(param1);
      }
      
      private function _hasProperty(param1:*) : Boolean
      {
         var _loc2_:String = null;
         var _loc3_:Boolean = false;
         for(_loc2_ in this._multiples)
         {
            if(_loc2_ == param1)
            {
               _loc3_ = true;
               break;
            }
         }
         return _loc3_;
      }
      
      override flash_proxy function setProperty(param1:*, param2:*) : void
      {
         if(param2 is int == false && param2 is Number == false)
         {
            return;
         }
         if(this._hasProperty(param1) == false)
         {
            this._multiples[param1] = Math.random() < 0.5 ? 2 : 3;
            this._additives[param1] = Math.floor(Math.random() * 100);
            this._subtractives[param1] = Math.floor(Math.random() * 100000);
         }
         this._values[param1] = param2 * this._multiples[param1] + this._additives[param1] - this._subtractives[param1];
      }
      
      override flash_proxy function getProperty(param1:*) : *
      {
         var _loc2_:* = undefined;
         if(this._hasProperty(param1) == false)
         {
            return 0;
         }
         _loc2_ = this._values[param1];
         _loc2_ += this._subtractives[param1];
         _loc2_ -= this._additives[param1];
         return _loc2_ / this._multiples[param1];
      }
   }
}

