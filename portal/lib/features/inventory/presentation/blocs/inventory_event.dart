abstract class InventoryEvent {}

class DownloadInventoryFile extends InventoryEvent {}
class UploadInventoryFile extends InventoryEvent {}
class LoadInventoryData extends InventoryEvent {}