//
// Created by Mario Viñas on 9/12/24.
//
#include <fstream>
#include <iostream>

using namespace std;

void printDisk(const vector<int> &disk) {
  for (const auto &c : disk) {
    if (c == -1) {
      cout << ".";
    } else {
      cout << c;
    }
  }
  cout << endl;
}

typedef vector<int> vi;

vi defrag(const vi &disk) {
  auto d = vi(disk);
  int lp = 0, rp = d.size() - 1;
  while (true) {
    while (d[lp] != -1) {
      lp++;
    }
    while (d[rp] == -1) {
      rp--;
    }
    if (rp <= lp) {
      break;
    }
    d[lp] = d[rp];
    d[rp] = -1;
  }
  return d;
}

vi defragInBlocks(const vi &disk) {
  vi d = vi(disk);
  int lp = 0, rp = d.size() - 1;
  while (true) {
    while (d[lp] != -1) {
      lp++;
    }
    while (d[rp] == -1) {
      rp--;
    }
    if (rp <= lp) {
      break;
    }

    cout << "lp: " << lp << " rp: " << rp << endl;

    auto space = 0;
    for (int i = lp; d[i] == -1; i++) {
      space++;
    }
    cout << "space " << space << endl;

    // Find first block that fits
    auto sz = 0;
    const auto fileNum = d[rp];
    for (int i = rp; d[i] == fileNum; i--) {
      sz++;
    }

    if (sz > space) {
      rp -= sz;
      continue;
    }

    for (int i = 0; i < sz; i++) {
      d[lp + i] = d[rp - i];
      d[rp - i] = -1;
    }
  }
  return d;
}

int main() {
  ifstream f("input-test");

  string line;
  getline(f, line);
  vi disk;
  int count = 0;
  for (auto i = 0; i < line.size(); i++) {
    const auto c = line[i];
    for (auto j = 0; j < c - '0'; j++) {
      if (i % 2 == 0) {
        disk.push_back(count);
      } else {
        disk.push_back(-1);
      }
    }

    if (i % 2 != 0) {
      count++;
    }
  }

  auto d_disk = defrag(disk);

  long checksum = 0;
  for (auto i = 0; i < d_disk.size(); i++) {
    if (d_disk[i] == -1) {
      break;
    }
    checksum += d_disk[i] * i;
  }
  cout << checksum << endl;

  printDisk(disk);

  auto d_diskInBlocks = defragInBlocks(disk);

  printDisk(d_diskInBlocks);
}