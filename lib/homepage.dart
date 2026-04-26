import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  var titleController = TextEditingController();
  var descController = TextEditingController();

  String uid=" ";
  String userCollection="user";
  String noteCollectionPath = "notes";
  FirebaseFirestore? firestore;
  List<QueryDocumentSnapshot<Map<String, dynamic>>> mData = [];

  @override
  void initState() {
    super.initState();
    firestore = FirebaseFirestore.instance;
    initilazeUID();
  }

  void initilazeUID()async{
    SharedPreferences prefs=await SharedPreferences.getInstance();
    uid=prefs.getString("uid")??"";
    setState(() {

    });
  }

  void addNote({
    required String title,
    required String desc,
    required int createdAt,
  }) async {

    //add note in collection
    var docRef = await firestore!.collection(userCollection).doc(uid).collection(noteCollectionPath).add({
      "title": title,
      "desc": desc,
      "createdAt": createdAt,
    });

    print("Doc Created with ${docRef.id}");
    setState(() {});
  }

  void updateNote({
    required String title,
    required String desc,
    required String docId,
  }) async {

    //update note in collection
    firestore!.collection(userCollection).doc(uid).collection(noteCollectionPath).doc(docId).update({
      "title": title,
      "desc": desc,
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(title: Center(child: Text('Home'))),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        //calling data from firestore
        stream: firestore!.collection(userCollection).doc(uid).collection(noteCollectionPath).snapshots(),
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          if (snapshot.hasData) {
            mData = snapshot.data!.docs;
            return mData.isNotEmpty
                ? ListView.builder(
                    itemCount: mData.length,
                    itemBuilder: (_, index) {
                      return Card(
                        color: Colors.pink.shade100,
                        child: ListTile(
                          title: Text(mData[index].data()["title"]),
                          subtitle: Text(mData[index].data()["desc"]),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () {
                        
                                  titleController.text=mData[index].data()["title"];
                                  descController.text=mData[index].data()["desc"];
                                  showModalBottomSheet(
                                    context: context,
                                    builder: (context) =>
                                        mySheet(headName: "Update Note",
                                        isUpdate: true,
                                          docId: mData[index].id
                                        ),
                                  );
                                },
                                icon: Icon(Icons.edit_note),
                              ),
                        
                              IconButton(
                                onPressed: () {
                                  showModalBottomSheet(
                                    context: context,
                                    builder: (context) {
                                      return Container(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 21,
                                          horizontal: 11,
                                        ),
                                        width: double.infinity,
                                        height: 150,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "You are sure to delete ?",
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            SizedBox(height: 15),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                OutlinedButton(
                                                  onPressed: () {
                        
                                                    //delete note from collection
                                                    firestore!.collection(userCollection).doc(uid)
                                                        .collection(
                                                          noteCollectionPath,
                                                        )
                                                        .doc(mData[index].id)
                                                        .delete();
                                                    setState(() {});
                                                    Navigator.pop(context);
                                                  },
                                                  child: Text(
                                                    "Yes",
                                                    style: TextStyle(
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(width: 10),
                                                OutlinedButton(
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                  },
                                                  child: Text("No"),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  );
                                },
                                icon: Icon(Icons.delete),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  )
                : Center(child: Text('No Notes yet!!'));
          }

          return Container();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          titleController.clear();
          descController.clear();
          showModalBottomSheet(
            context: context,
            builder: (_) {
              return mySheet(headName: "Add Note");
            },
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }

  Widget mySheet({
    required String headName,
    bool isUpdate = false,
    String docId = " ",
  }) {
    return Container(
      padding: EdgeInsets.all(11),
      width: double.infinity,
      child: Column(
        children: [
          Text(
            "$headName",
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 11),
          TextField(
            controller: titleController,
            decoration: InputDecoration(
              labelText: "Title",
              hintText: 'Enter title here..',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          SizedBox(height: 11),
          TextField(
            controller: descController,
            maxLines: 5,

            decoration: InputDecoration(
              alignLabelWithHint: true,
              labelText: "Description",
              hintText: 'Enter description here..',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          SizedBox(height: 11),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () {
                  if (isUpdate) {
                    updateNote(
                      title: titleController.text,
                      desc: descController.text,
                      docId: docId,
                    );
                  } else {
                    addNote(
                      title: titleController.text,
                      desc: descController.text,
                      createdAt: DateTime.now().millisecondsSinceEpoch,
                    );
                  }
                  Navigator.pop(context);

                },
                child: Text(isUpdate?"Update":'Save'),
              ),
              SizedBox(width: 10),
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text('Cancel'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
