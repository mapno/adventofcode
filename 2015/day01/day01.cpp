//
// Created by Mario Viñas on 19/12/24.
//
#include <iostream>
#include <fstream>

using namespace std;

int main() {
  ifstream f("2015/day01/input.txt");
  string line;
  getline(f, line);

  int count = 0, pos = 0;
  for (int i = 0; i < line.length(); i++) {
    if (pos == 0 && count == -1) {
      pos = i;
    }

    if (line[i] == '(') {
      count++;
    } else if (line[i] == ')') {
      count--;
    }
  }

  cout << "Part 1 " << count << endl;
  cout << "Part 2 " << pos << endl;
}