class Note
{
  String? note , id,image ;
  Note ({ this.id, this.note,this.image});
  Note.fromjson({Map<String,dynamic>?note}){}
  tojson ()
  {
    return {"id":id, "note":note ,"image":image};
  }

}