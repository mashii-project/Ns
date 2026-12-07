package ninjasaga.linkage
{
   public class ListDisplayDataManager
   {
      
      private var menuPageId:int = 0;
      
      private var pageMax:int = 0;
      
      private var listLength:int = 0;
      
      private var totalPageCount:int = 0;
      
      public function ListDisplayDataManager(param1:int)
      {
         super();
         this.pageMax = param1;
      }
      
      public function getMenuPageId() : int
      {
         return this.menuPageId;
      }
      
      public function setMenuPageIdZero() : void
      {
         this.menuPageId = 0;
      }
      
      public function getListLength() : int
      {
         return this.listLength;
      }
      
      public function setListLength(param1:int) : void
      {
         this.listLength = param1;
         this.updateTotalPageCount();
      }
      
      public function nextOnePage() : void
      {
         ++this.menuPageId;
      }
      
      public function prevOnePage() : void
      {
         --this.menuPageId;
      }
      
      public function canPrevPage() : Boolean
      {
         return this.menuPageId <= 0;
      }
      
      public function canNextPage() : Boolean
      {
         return this.menuPageId >= this.totalPageCount - 1;
      }
      
      public function getTotalPageCount() : int
      {
         return this.totalPageCount;
      }
      
      public function getListIndexOnCurrentPage(param1:int) : int
      {
         return this.menuPageId * this.pageMax + param1;
      }
      
      public function indexOfListPosOnCurrentPage(param1:int) : int
      {
         return !this.isListPosOnCurrentPage(param1) ? -1 : int(param1 % this.pageMax);
      }
      
      private function updateTotalPageCount() : void
      {
         this.totalPageCount = (this.listLength + this.pageMax - 1) / this.pageMax;
      }
      
      private function isListPosOnCurrentPage(param1:int) : Boolean
      {
         return this.menuPageId == int(param1 / this.pageMax);
      }
   }
}

