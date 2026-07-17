import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String statecode = "STATE490345623123STATE";
const Map<String, Color> states = {"red": Colors.red, "green": Colors.green, "yellow": Colors.yellow};

void exit(context, times) {
  for (int n = 0; n < times; n++) {
    Navigator.of(context).pop();
  }
}

void addNewItem(List<String?> keys, newValue, Map<String, List<String>> currentMap, SharedPreferences? spMap, bool isNewGroup) {
  // keys[0] = dropdownValue WITH isNewGroup = false
  // keys[1] = labelNameController.text WITH isNewGroup = true

  newValue = newValue + statecode + "red";

  if (isNewGroup == false) { // if we won't create a new group and we will add to an existing group
    currentMap[keys[0]]?.add(newValue);
    spMap?.setStringList(keys[0]!, currentMap[keys[0]]!);
  } else { // if we will create a new group
    currentMap[keys[1]!] = [newValue];
    spMap?.setStringList(keys[1]!, [newValue]);
  }
}

void removeItem(key, int index, Map<String, List<String>> currentMap, SharedPreferences? spMap) {
  currentMap[key]?.removeAt(index);

  if (currentMap[key]?.isEmpty ?? "" != "") {
    currentMap.remove(key);
    spMap?.remove(key);
  } else {
    spMap?.setStringList(key, currentMap[key]!);
  }
}

void removeAGroup(key, Map<String, List<String>> currentMap, SharedPreferences? spMap) {
  currentMap.remove(key);
  spMap?.remove(key);
}

void renameItemInGroup(key, int index, newValue, Map<String, List<String>> currentMap, SharedPreferences? spMap) {
  currentMap[key]?[index] = newValue + statecode + currentMap[key]?[index].split(statecode)[1];
  spMap?.setStringList(key, currentMap[key]!);
}

void renameAGroup(key, newKey, Map<String, List<String>> currentMap, SharedPreferences? spMap) {
  currentMap[newKey] = currentMap[key] ?? [];
  currentMap.remove(key);
  spMap?.setStringList(newKey, currentMap[newKey]!);
  spMap?.remove(key);
}

void changeState(key, index, newState, Map<String, List<String>> currentMap, SharedPreferences? spMap) {
  currentMap[key]![index] = currentMap[key]![index].split(statecode)[0] + statecode + newState;
  spMap?.setStringList(key, currentMap[key]!);
}