package de.polygonal.ds.sort
{
   import de.polygonal.ds.SListNode;
   
   public function sLinkedInsertionSort(param1:SListNode, param2:Boolean = false) : SListNode
   {
      var _loc10_:* = undefined;
      var _loc3_:* = 0;
      var _loc4_:Number = NaN;
      var _loc5_:Array = [];
      var _loc6_:* = 0;
      var _loc7_:SListNode = param1;
      var _loc8_:SListNode = param1;
      while(_loc8_)
      {
         var _loc11_:*;
         _loc5_[_loc11_ = _loc10_ = _loc6_++] = _loc8_.data;
         _loc8_ = _loc8_.next;
      }
      if(_loc6_ <= 1)
      {
         return _loc7_;
      }
      var _loc9_:* = 1;
      while(_loc9_ < _loc6_)
      {
         _loc4_ = Number(_loc5_[_loc9_]);
         _loc3_ = int(_loc9_);
         while(_loc3_ > 0 && _loc5_[int(_loc3_ - 1)] > _loc4_)
         {
            _loc5_[_loc3_] = _loc5_[int(_loc3_ - 1)];
            _loc3_--;
         }
         _loc5_[_loc3_] = _loc4_;
         _loc9_++;
      }
      _loc8_ = _loc7_;
      _loc9_ = 0;
      while(_loc8_)
      {
         _loc8_.data = _loc5_[_loc9_++];
         _loc8_ = _loc8_.next;
      }
      return _loc7_;
   }
}

