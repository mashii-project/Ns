package de.polygonal.ds.sort
{
   import de.polygonal.ds.SListNode;
   
   public function sLinkedInsertionSortCmp(param1:SListNode, param2:Function, param3:Boolean = false) : SListNode
   {
      var _loc11_:* = undefined;
      var _loc4_:* = 0;
      var _loc5_:* = 0;
      var _loc6_:* = undefined;
      var _loc7_:Array = [];
      var _loc8_:* = 0;
      var _loc9_:SListNode = param1;
      var _loc10_:SListNode = param1;
      while(_loc10_)
      {
         var _loc12_:*;
         _loc7_[_loc12_ = _loc11_ = _loc8_++] = _loc10_.data;
         _loc10_ = _loc10_.next;
      }
      if(param3)
      {
         if(_loc8_ <= 1)
         {
            return _loc9_;
         }
         _loc5_ = 1;
         while(_loc5_ < _loc8_)
         {
            _loc6_ = _loc7_[_loc5_];
            _loc4_ = int(_loc5_);
            while(_loc4_ > 0 && param2(_loc7_[int(_loc4_ - 1)],_loc6_) < 0)
            {
               _loc7_[_loc4_] = _loc7_[int(_loc4_ - 1)];
               _loc4_--;
            }
            _loc7_[_loc4_] = _loc6_;
            _loc5_++;
         }
      }
      else
      {
         if(_loc8_ <= 1)
         {
            return _loc9_;
         }
         _loc5_ = 1;
         while(_loc5_ < _loc8_)
         {
            _loc6_ = _loc7_[_loc5_];
            _loc4_ = int(_loc5_);
            while(_loc4_ > 0 && param2(_loc7_[int(_loc4_ - 1)],_loc6_) > 0)
            {
               _loc7_[_loc4_] = _loc7_[int(_loc4_ - 1)];
               _loc4_--;
            }
            _loc7_[_loc4_] = _loc6_;
            _loc5_++;
         }
      }
      _loc10_ = _loc9_;
      _loc5_ = 0;
      while(_loc10_)
      {
         _loc10_.data = _loc7_[_loc5_++];
         _loc10_ = _loc10_.next;
      }
      return _loc9_;
   }
}

