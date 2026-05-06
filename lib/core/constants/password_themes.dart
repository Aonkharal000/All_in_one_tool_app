class PasswordThemeData {
  // Animals Theme
  static const List<String> animals = [
    "Tiger", "Panda", "Zebra", "Lion", "Wolf", "Eagle", "Shark",
    "Rabbit", "Monkey", "Falcon", "Panther", "Jaguar", "Rhino",
    "Koala", "Python", "Cheetah", "Dolphin", "Griffin"
  ];

  // Countries Theme
  static const List<String> countries = [
    "Spain", "Japan", "Brazil", "Turkey", "Norway", "Canada",
    "Egypt", "Italy", "France", "Mexico", "Germany", "Russia",
    "Jordan", "Greece", "Sweden", "Kuwait", "Oman", "Qatar"
  ];

  // Cars Theme
  static const List<String> cars = [
    "Tesla", "Audi", "Ferrari", "Porsche", "Toyota", "BMW",
    "Honda", "Lexus", "Ford", "Bugatti", "Bentley", "Mazda",
    "Nissan", "Jaguar", "Subaru", "Volvo", "Hummer", "Civic"
  ];

  // Nature Theme
  static const List<String> nature = [
    "River", "Mountain", "Forest", "Ocean", "Desert", "Valley",
    "Cloud", "Storm", "Rain", "Winter", "Summer", "Spring",
    "Galaxy", "Planet", "Meteor", "Shadow", "Flame", "Crystal"
  ];

  // Helper method to get list by theme name
  static List<String> getListByTheme(String theme) {
    switch (theme) {
      case "Animal":
        return animals;
      case "Country":
        return countries;
      case "Car":
        return cars;
      case "Nature":
        return nature;
      default:
        return [];
    }
  }
}