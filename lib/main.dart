import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'utils.dart';

// storage
SharedPreferences? prefs;
Map<String, List<String>> items = {};
TextEditingController taskNameController = TextEditingController();
TextEditingController labelNameController = TextEditingController();

int dependsOn = 0;
String? dropdownValue;
String currentChosenKey = "";
Function? mainAppReload;

// DropDownMenu

class DropDownMenuWidget extends StatefulWidget {
  const DropDownMenuWidget({super.key});

  @override
  State<DropDownMenuWidget> createState() => _DropDownMenuWidgetState();
}

class _DropDownMenuWidgetState extends State<DropDownMenuWidget> {
  List<DropdownMenuItem<String>> buildItems() {
    List<DropdownMenuItem<String>> menuItems = [];
    items.forEach(
          (key, value) {
        menuItems.add(
          DropdownMenuItem(
            alignment: AlignmentDirectional.centerStart,
            value: key,
            child: Text(key),
          ),
        );
      },
    );
    return menuItems;
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButton<String>(
      value: dropdownValue,
      alignment: AlignmentDirectional.centerEnd,
      isExpanded: true,
      items: buildItems(),
      onChanged: (String? value) {
        dropdownValue = value!;
        setState(() {});
      },
    );
  }
}

/*
######################################################################################################
######################################################################################################
*/

// Tasks

void createTask(context, reload) {
  if (taskNameController.text == ""){
    return;
  }
  if (dependsOn == 0 && (dropdownValue == null || dropdownValue == "")) {
    return;
  }
  if (dependsOn == 1 && labelNameController.text == "") {
    return;
  } else {
    addNewItem([dropdownValue, labelNameController.text], taskNameController.text, items, prefs, dependsOn == 1 ? true : false);
  }

  exit(context, 1);
  taskNameController.clear();
  labelNameController.clear();
  dropdownValue = items.keys.toList()[0];
  reload(() {});
  mainAppReload!((){});
}

void renameTask(context, reload, int index, newValue) {
  renameItemInGroup(currentChosenKey, index, newValue, items, prefs);
  exit(context, 2);
  reload((){});
}

void removeTask(BuildContext context, reload, int index) {
  removeItem(currentChosenKey, index, items, prefs);
  exit(context, 1);
  reload(() {});
  mainAppReload!(() {});
}

void renameGroup(context, reload, key, newKey) {
  renameAGroup(key, newKey, items, prefs);
  exit(context, 2);
  reload(() {});
}

void removeGroup(context, reload, key) {
  removeAGroup(key, items, prefs);
  exit(context, 1);
  reload(() {});
}

/*
######################################################################################################
######################################################################################################
*/

// BIG DIALOGS

void createTaskDialog(context, reload, {String? defaultValue}) {
  dependsOn = 0;
  if (defaultValue != null) {
    dropdownValue = defaultValue;
  }
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          title: const Text("Add New Task"),
          content: SizedBox(
            height: 250,
            child: Column(
              children: [
                TextField(
                  controller: taskNameController,
                ),
                const SizedBox(
                  height: 30,
                ),
                Expanded(
                  child: DefaultTabController(
                    length: 2,
                    child: Column(
                      children: [
                        TabBar(
                          onTap: (int index) {
                            dependsOn = index;
                          },
                          tabs: const [
                            Tab(
                              text: "Existing Group",
                            ),
                            Tab(
                              text: "New Group",
                            ),
                          ],
                        ),
                        SizedBox(
                          width: 200,
                          height: 100,
                          child: TabBarView(
                            children: [
                              const Center(
                                child: SizedBox(
                                  width: 200,
                                  child: DropDownMenuWidget(),
                                ),
                              ),
                              Center(
                                child: TextField(
                                  controller: labelNameController,
                                ),
                              )
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                dropdownValue = items.keys.toList()[0];
                exit(context, 1);
              },
              child: const Text("cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                createTask(context, reload);
              },
              child: const Text("create"),
            ),
          ],
        );
      });
    },
  );
}



void mainGroupDialog(context, reload, String key) async {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text("Operations on a group"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ElevatedButton(
              onPressed: () {
                exit(context, 1);
              },
              child: const Text("cancel"),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ElevatedButton(
              onPressed: () async {
                renameGroupDialog(context, reload, key);
              },
              child: const Text("rename"),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ElevatedButton(
              onPressed: () async {
                removeGroup(context, reload, key);
              },
              child: const Text("remove"),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ElevatedButton(
              onPressed: () async {
                exit(context, 1);
                Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context) {
                  currentChosenKey = key;
                  return const TasksPage();
                }));
              },
              child: const Text("See tasks"),
            ),
          ),
        ],
      );
    },
  );
}



void mainTaskDialog(context, reload, int index) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text("Operations on a task"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ElevatedButton(
              onPressed: () {
                exit(context, 1);
              },
              child: const Text("cancel"),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ElevatedButton(
              onPressed: () async {
                renameTaskDialog(context, reload, index);
              },
              child: const Text("rename"),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ElevatedButton(
              onPressed: () async {
                removeTask(context, reload, index);
              },
              child: const Text("remove"),
            ),
          ),
        ],
      );
    },
  );
}


/*
######################################################################################################
######################################################################################################
*/

// SMALL DIALOGS

void renameTaskDialog(context, reload, index) {
  TextEditingController tempValue = TextEditingController();
  showDialog(context: context, builder: (context) {
    return StatefulBuilder(builder: (context, setState) {
      return AlertDialog(
        title: const Text("rename task"),
        content: TextField(controller: tempValue,),
        actions: [
          ElevatedButton(onPressed: () {
            exit(context, 1);
          }, child: const Text("cancel")),
          ElevatedButton(onPressed: () {
            if (tempValue.text != ""){
              renameTask(context, reload, index, tempValue.text);
            }
          }, child: const Text("rename"))
        ],
      );
    });
  });
}


void renameGroupDialog(context, reload, key) {
  TextEditingController tempValue = TextEditingController();
  showDialog(context: context, builder: (context) {
    return StatefulBuilder(builder: (context, setState) {
      return AlertDialog(
        title: const Text("rename Group"),
        content: TextField(controller: tempValue,),
        actions: [
          ElevatedButton(onPressed: () {
            exit(context, 1);
          }, child: const Text("cancel")),
          ElevatedButton(onPressed: () {
            if (tempValue.text != ""){
              renameGroup(context, reload, key, tempValue.text);
            }
          }, child: const Text("rename"))
        ],
      );
    });
  });
}

/*
######################################################################################################
######################################################################################################
######################################################################################################
######################################################################################################
*/


void exportData() {

}

// APP

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // storage initializing
  prefs = await SharedPreferences.getInstance();
  prefs!.getKeys().forEach((key) {

    List<String>? stringList = prefs!.getStringList(key);
    if (stringList != null) {
      items[key] = stringList;
    }
  });
  if (items.keys.isNotEmpty) {
    dropdownValue = items.keys.toList()[0];
  }
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  @override
  Widget build(BuildContext context) {
    mainAppReload = setState;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text("To Do App"),
          elevation: 4,
          shadowColor: Colors.black,
          actions: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: IconButton(onPressed: () {

              }, icon: const Icon(Icons.download)),
            )
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.only(left: 8, right: 8, top: 16),
          child: ListView.separated(
            itemBuilder: (BuildContext context, int index) {
              String itemKey = items.keys.toList()[index];
              return ElevatedButton(
                style: const ButtonStyle(
                  shape: WidgetStatePropertyAll<OutlinedBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(
                        Radius.circular(5),
                      ),
                    ),
                  ),
                  alignment: Alignment.centerLeft,
                ),
                onPressed: () {
                  mainGroupDialog(context, setState, itemKey);
                },
                child: Padding(
                  padding: const EdgeInsets.only(top: 10.0, bottom: 10.0),
                  child: Text(
                    itemKey,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              );
            },
            itemCount: items.length,
            separatorBuilder: (BuildContext context, int index) {
              return const SizedBox(
                height: 20,
              );
            },
          ),
        ),
        floatingActionButton: Builder(builder: (context) {
          return FloatingActionButton(
            onPressed: () {
              createTaskDialog(context, setState);
            },
            child: const Icon(Icons.add),
          );
        }),
      ),
    );
  }
}


class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tasks"),
        elevation: 4,
        shadowColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 8, right: 8, top: 16),
        child: ListView.separated(
          itemBuilder: (BuildContext context, int index) {
            List<String> MainValue = items[currentChosenKey]![index].split(statecode);
            String value = MainValue[0];

            return ElevatedButton(
              style: const ButtonStyle(
                shape: WidgetStatePropertyAll<OutlinedBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(5),
                    ),
                  ),
                ),
                alignment: Alignment.centerLeft,
              ),
              onPressed: () {
                mainTaskDialog(context, setState, index);
              },
              child: Padding(
                padding: const EdgeInsets.only(top: 10.0, bottom: 10.0),
                child: Container(
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        value,
                        style: const TextStyle(fontSize: 18),
                      ),
                      TextButton(
                        style: const ButtonStyle(
                          minimumSize: WidgetStatePropertyAll(Size.fromRadius(20)),
                          padding: WidgetStatePropertyAll(EdgeInsets.zero),
                        ),
                        onPressed: (){
                          String newState = "";
                          if (MainValue[1] == "red") {
                            newState = "yellow";
                          } else if (MainValue[1] == "yellow") {
                            newState = "green";
                          } else {
                            newState = "red";
                          }

                          changeState(currentChosenKey, index, newState, items, prefs);
                          setState(() {

                          });
                        },
                        child: CircleAvatar(
                          radius: 10,
                          backgroundColor: states[MainValue[1]],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            );
          },
          itemCount: items[currentChosenKey]?.length == null ? 0 : items[currentChosenKey]!.length,
          separatorBuilder: (BuildContext context, int index) {
            return const SizedBox(
              height: 20,
            );
          },
        ),
      ),
      floatingActionButton: Builder(builder: (context) {
        return FloatingActionButton(
          onPressed: () {
            createTaskDialog(context, setState, defaultValue: currentChosenKey);
          },
          child: const Icon(Icons.add),
        );
      }),
    );
  }
}
