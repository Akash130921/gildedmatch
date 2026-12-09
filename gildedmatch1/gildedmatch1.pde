// Gilded Match
// This is my card game for the Processing assignment.
// Click a card in your hand that matches the target.
// Win with 5 points. You have 3 chances.
// The skull on the cards is a picture in data/skull.png. Everything else is drawn with code.

final int SPADES = 0;
final int CLUBS = 1;
final int HEARTS = 2;
final int DIAMONDS = 3;
final int WIN_SCORE = 5;
final int MAX_CHANCES = 3;
final int MISS_FLASH_FRAMES = 22;
final int LOWEST_RANK = 2;
final int HIGHEST_RANK = 10;
final int SUIT_COUNT = 4;
final int TARGET_X = 353;
final int TARGET_Y = 203;
final int HAND_Y = 490;
final int CARD_WIDTH = 136;
final int CARD_HEIGHT = 184;

final int TABLE = 0xff0b090d;
final int PLUM = 0xff271a30;
final int DARK_PLUM = 0xff201828;
final int BRASS = 0xff8f6a36;
final int GOLD = 0xffd2af77;
final int IVORY = 0xfff4dfb6;
final int RED = 0xffc34a58;
final int SHADOW = 0xff08080a;

PImage skullImage;
Card target;
Card movingCard;
Card[] hand = new Card[3];
RoundStatus status;

// Set up the Processing window and start the first round.
void setup() {
  size(880, 660);
  smooth();
  frameRate(60);
  // Load the card artwork once so every card can share it.
  skullImage = loadImage("skull.png");
  resetGame();
}

// Use the same opening so both first choices are easy to try.
void resetGame() {
  status = new RoundStatus();
  target = new Card(7, SPADES, TARGET_X, TARGET_Y);
  hand[0] = new Card(7, HEARTS, handX(0), HAND_Y);
  hand[1] = new Card(7, CLUBS, handX(1), HAND_Y);
  hand[2] = new Card(4, CLUBS, handX(2), HAND_Y);
  movingCard = null;
}

// Keep the three hand slots evenly spaced on the table.
int handX(int slot) {
  return 260 + slot * 180;
}

// Update the game first, then draw the board and feedback.
void draw() {
  updateGame();
  drawTable();
  status.display();
  drawRule();
  target.display(GOLD);

  // The moving card is drawn afterward so it can pass over the hand.
  for (int slot = 0; slot < hand.length; slot++) {
    Card card = hand[slot];
    if (card != movingCard) {
      int edge = BRASS;
      if (card.contains(mouseX, mouseY) && movingCard == null && !status.finished()) {
        edge = GOLD;
      }
      card.display(edge);
    }
  }
  if (movingCard != null) {
    movingCard.display(IVORY);
  }
  if (status.finished() && status.feedbackFrames == 0) {
    drawResult();
  }
  drawLabels();
}

// Move cards and score a match once the played card reaches the target.
void updateGame() {
  status.update();
  // Update each hand card because it may be moving or flashing.
  for (int slot = 0; slot < hand.length; slot++) {
    hand[slot].update();
  }
  if (movingCard == null || movingCard.framesMoving > 0) {
    return;
  }
  // Wait for the slide to finish before changing the target and rule.
  target = movingCard;
  movingCard = null;
  status.correct++;
  status.matchRank = !status.matchRank;

  // Only the played slot is refilled. The other two cards can be planned around.
  for (int slot = 0; slot < hand.length; slot++) {
    if (hand[slot] == target) {
      hand[slot] = drawReplacement(slot);
      break;
    }
  }
}

// Play a clicked hand card when the board is ready.
void mousePressed() {
  if (status.finished() || movingCard != null || status.feedbackFrames > 0) {
    return;
  }
  // Only a click inside one of the three hand cards counts as a play.
  for (int slot = 0; slot < hand.length; slot++) {
    Card card = hand[slot];
    if (card.contains(mouseX, mouseY)) {
      if (matches(card)) {
        movingCard = card;
        card.slideTo(TARGET_X, TARGET_Y);
      } else {
        // Block another click until the red feedback has time to show.
        card.flashFrames = MISS_FLASH_FRAMES;
        status.chances--;
        status.feedbackFrames = MISS_FLASH_FRAMES;
      }
      break;
    }
  }
}

// Let R start a fresh game from any screen.
void keyPressed() {
  if (key == 'r' || key == 'R') {
    resetGame();
  }
}

// Check a hand card against the current target and rule.
boolean matches(Card card) {
  return matchesRule(card.rank, card.suit);
}

// Compare just the part of the card that the rule board shows.
boolean matchesRule(int rank, int suit) {
  if (status.matchRank) {
    return rank == target.rank;
  }
  return suit == target.suit;
}

// Fill the open slot and leave the other two cards in place.
Card drawReplacement(int openSlot) {
  boolean needsMatch = true;

  // Check whether either kept card can already be played next turn.
  for (int slot = 0; slot < hand.length; slot++) {
    if (slot != openSlot && matches(hand[slot])) {
      needsMatch = false;
    }
  }

  // Keep ranks and suits at the same index so we can pick a whole card.
  int deckSize = (HIGHEST_RANK - LOWEST_RANK + 1) * SUIT_COUNT;
  int[] possibleRanks = new int[deckSize];
  int[] possibleSuits = new int[deckSize];
  int cardCount = 0;

  // Try every rank and suit. Force a match only when the hand needs one.
  for (int rank = LOWEST_RANK; rank <= HIGHEST_RANK; rank++) {
    for (int suit = 0; suit < SUIT_COUNT; suit++) {
      if ((!needsMatch || matchesRule(rank, suit)) && !isVisibleCard(rank, suit)) {
        possibleRanks[cardCount] = rank;
        possibleSuits[cardCount] = suit;
        cardCount++;
      }
    }
  }

  int pick = int(random(cardCount));
  return new Card(possibleRanks[pick], possibleSuits[pick], handX(openSlot), HAND_Y);
}

// Skip cards that are already face up. The target is still in its old slot here.
boolean isVisibleCard(int rank, int suit) {
  for (int slot = 0; slot < hand.length; slot++) {
    Card card = hand[slot];
    if (card.rank == rank && card.suit == suit) {
      return true;
    }
  }
  return false;
}

// Draw the table, border and slots behind the cards.
void drawTable() {
  background(TABLE);
  panel(440, 347, 838, 553, 23, 0xff100d12, 0xff71513a);
  panel(440, 347, 827, 542, 20, 0xff211822, 0xff3b2b2b);
  panel(440, 347, 813, 528, 18, 0xff140f19, 0xff9e7b50);

  // Fine scratches and a dim, woven diamond pattern stay behind the playing area.
  for (int x = 55; x < 833; x += 8) {
    for (int y = 89; y < 603; y += 7) {
      if (noise(x * 0.25f, y * 0.3f) > 0.59f) {
        stroke(255, 215, 162, 22);
        point(x, y);
      }
    }
  }
  // Repeat the small diamonds down both sides of the table.
  for (int y = 117; y < 586; y += 27) {
    drawDiamond(87, y, 5, 0xff3f2c38);
    drawDiamond(793, y, 5, 0xff3f2c38);
    drawDiamond(101, y + 12, 3, 0xff352632);
    drawDiamond(779, y + 12, 3, 0xff352632);
  }

  drawCorner(48, 105, 1, 1);
  drawCorner(832, 105, -1, 1);
  drawCorner(48, 590, 1, -1);
  drawCorner(832, 590, -1, -1);
  panel(TARGET_X, TARGET_Y, 171, 216, 18, 0xff151015, 0xff6c4d36);
  panel(TARGET_X, TARGET_Y, 157, 202, 14, 0xff0e0d11, 0xff4b3549);
  // Draw an empty frame for each hand slot, even while a card is moving.
  for (int slot = 0; slot < hand.length; slot++) {
    panel(handX(slot), HAND_Y, 150, 196, 16, 0xff110e15, 0xff49343d);
  }
}

// Mirror the same gold ornament into each corner.
void drawCorner(int x, int y, int xDirection, int yDirection) {
  stroke(BRASS);
  strokeWeight(1.5f);
  line(x, y + 29 * yDirection, x, y + 9 * yDirection);
  line(x, y + 9 * yDirection, x + 9 * xDirection, y);
  line(x + 9 * xDirection, y, x + 29 * xDirection, y);
  drawDiamond(x + 15 * xDirection, y + 15 * yDirection, 5, GOLD);
}

// Outline a diamond from four points.
void drawDiamond(float x, float y, float size, int ink) {
  noFill();
  stroke(ink);
  strokeWeight(1);
  quad(x, y - size, x + size, y, x, y + size, x - size, y);
}

// I built this skull from circles and triangles. It is also the backup for the card picture.
void drawSeal(float x, float y, float size, int bone, int ember) {

  // A few uneven strokes suggest engraved fire around the seal.
  strokeWeight(1.3f * size);
  for (int i = 0; i < 13; i++) {
    float angle = -PI + i * PI / 12;
    float dx = cos(angle);
    float dy = sin(angle);
    float reach = 38 + (i % 3) * 5;
    stroke(ember);
    line(x + (dx * 30) * size, y + (dy * 29) * size, x + (dx * reach - dy * 3) * size, y + (dy * reach + dx * 3) * size);
    stroke(0xff74402f);
    line(x + (dx * 29) * size, y + (dy * 26) * size, x + (dx * (reach - 8)) * size, y + (dy * (reach - 8)) * size);
  }
  noFill();
  stroke(ember);
  ellipse(x, y, 70 * size, 76 * size);
  stroke(bone);
  strokeWeight(1 * size);
  ellipse(x, y, 62 * size, 68 * size);
  noStroke();
  fill(bone);
  ellipse(x, y - 5 * size, 49 * size, 49 * size);
  quad(x - 22 * size, y + 6 * size, x + 22 * size, y + 6 * size, x + 12 * size, y + 24 * size, x - 12 * size, y + 24 * size);
  rect(x - 8 * size, y + 21 * size, 16 * size, 9 * size, 2 * size);

  fill(0xff171119);
  ellipse(x - 11 * size, y + 3 * size, 14 * size, 11 * size);
  ellipse(x + 11 * size, y + 3 * size, 14 * size, 11 * size);
  triangle(x, y + 5 * size, x - 4 * size, y + 15 * size, x + 4 * size, y + 15 * size);
  stroke(0xff30202a);
  strokeWeight(1.5f * size);
  // Keep the teeth evenly spaced across the jaw.
  for (int tooth = -6; tooth <= 6; tooth += 4) {
    line(x + (tooth) * size, y + 20 * size, x + (tooth) * size, y + 29 * size);
  }
  drawDiamond(x, y - 15 * size, 4 * size, 0xff5e4330);
}

// Use fixed noise coordinates so the card grain stays still as the card moves.
void drawFineWear(float x, float y) {
  strokeWeight(1);
  // Sample a small grid over the inside of the card face.
  for (int across = -53; across <= 53; across += 5) {
    for (int down = -78; down <= 78; down += 5) {
      float grain = noise(across * 0.18f + 12, down * 0.23f + 30);
      if (grain > 0.54f) {
        stroke(241, 207, 147, grain * 42);
        point(x + across, y + down);
      }
    }
  }
}

// Show which rank or suit the player needs to match right now.
void drawRule() {
  panel(604, 218, 226, 104, 13, DARK_PLUM, BRASS);
  panel(557, 218, 65, 66, 9, PLUM, GOLD);
  panel(651, 218, 65, 66, 9, PLUM, GOLD);
  stroke(IVORY);
  strokeWeight(4);
  line(597, 214, 611, 214);
  line(597, 222, 611, 222);

  if (status.matchRank) {
    drawNumber(target.rank, 557, 218, 27, IVORY);
    drawNumber(target.rank, 651, 218, 27, IVORY);
  } else {
    drawSuit(target.suit, 557, 216, 28, suitInk(target.suit));
    drawSuit(target.suit, 651, 216, 28, suitInk(target.suit));
  }
}

// Dim the board so the result can be read on top of it.
void drawResult() {
  noStroke();
  fill(8, 8, 10, 228);
  rect(0, 0, width, height);
  panel(width / 2, height / 2, 380, 200, 17, DARK_PLUM, GOLD);
}

// Share two text calls between the rule labels and the result screen.
void drawLabels() {
  textAlign(CENTER, CENTER);
  String title = "NOW: MATCH SUIT";
  String subtitle = "NEXT: MATCH RANK";
  int x = 604;
  int titleY = 146;
  int subtitleY = 291;
  int titleSize = 16;
  if (status.matchRank) {
    title = "NOW: MATCH RANK";
    subtitle = "NEXT: MATCH SUIT";
  }
  if (status.finished() && status.feedbackFrames == 0) {
    title = "Hand Lost";
    if (status.correct == WIN_SCORE) {
      title = "Hand Won";
    }
    subtitle = "Press R to play again";
    x = width / 2;
    titleY = height / 2 - 24;
    subtitleY = height / 2 + 32;
    titleSize = 36;
  }
  fill(IVORY);
  textSize(titleSize);
  text(title, x, titleY);
  fill(GOLD);
  textSize(15);
  text(subtitle, x, subtitleY);
}

// Use clipped corners for the board, card frames and rule panel.
void panel(float x, float y, float w, float h, float cut, int face, int edge) {
  float left = x - w / 2;
  float right = x + w / 2;
  float top = y - h / 2;
  float bottom = y + h / 2;
  fill(face);
  stroke(edge);
  strokeWeight(2);
  beginShape();
  vertex(left + cut, top);
  vertex(right - cut, top);
  vertex(right, top + cut);
  vertex(right, bottom - cut);
  vertex(right - cut, bottom);
  vertex(left + cut, bottom);
  vertex(left, bottom - cut);
  vertex(left, top + cut);
  endShape(CLOSE);
}

// Keep the red suits easy to distinguish from the other suits.
int suitInk(int suit) {
  if (suit == HEARTS || suit == DIAMONDS) {
    return RED;
  }
  return IVORY;
}

// Build each suit from circles and straight-sided shapes.
void drawSuit(int suit, float x, float y, float size, int ink) {
  float scale = size / 48.0f;
  noStroke();
  fill(ink);

  if (suit == DIAMONDS) {
    quad(x, y - 24 * scale, x + 24 * scale, y, x, y + 24 * scale, x - 24 * scale, y);
  } else if (suit == HEARTS) {
    ellipse(x - 11 * scale, y - 8 * scale, 23 * scale, 23 * scale);
    ellipse(x + 11 * scale, y - 8 * scale, 23 * scale, 23 * scale);
    quad(x - 22 * scale, y - 6 * scale, x + 22 * scale, y - 6 * scale, x + 16 * scale, y + 7 * scale, x, y + 23 * scale);
    triangle(x - 22 * scale, y - 6 * scale, x, y + 23 * scale, x - 16 * scale, y + 7 * scale);
  } else if (suit == SPADES) {
    triangle(x, y - 24 * scale, x - 21 * scale, y, x + 21 * scale, y);
    ellipse(x - 10 * scale, y + 3 * scale, 22 * scale, 22 * scale);
    ellipse(x + 10 * scale, y + 3 * scale, 22 * scale, 22 * scale);
    triangle(x, y + 5 * scale, x - 10 * scale, y + 22 * scale, x + 10 * scale, y + 22 * scale);
  } else {
    ellipse(x, y - 12 * scale, 23 * scale, 23 * scale);
    ellipse(x - 12 * scale, y + 4 * scale, 23 * scale, 23 * scale);
    ellipse(x + 12 * scale, y + 4 * scale, 23 * scale, 23 * scale);
    triangle(x, y + 5 * scale, x - 10 * scale, y + 22 * scale, x + 10 * scale, y + 22 * scale);
  }
}

// Keep a one- or two-digit rank centered at the given spot.
void drawNumber(int number, float x, float y, float digitHeight, int ink) {
  if (number >= 10) {
    drawDigit(number / 10, x - digitHeight * 0.34f, y, digitHeight, ink);
    drawDigit(number % 10, x + digitHeight * 0.34f, y, digitHeight, ink);
  } else {
    drawDigit(number, x, y, digitHeight, ink);
  }
}

// I used text() at first, but it looked too plain, so I drew the digits with lines.
void drawDigit(int digit, float x, float y, float digitHeight, int ink) {
  float halfWidth = digitHeight * 0.24f;
  float halfHeight = digitHeight / 2;
  float left = x - halfWidth;
  float right = x + halfWidth;
  float top = y - halfHeight;
  float bottom = y + halfHeight;

  stroke(ink);
  strokeWeight(digitHeight * 0.14f);
  strokeCap(SQUARE);

  if (digit == 0) {
    line(left, top, right, top);
    line(right, top, right, bottom);
    line(left, bottom, right, bottom);
    line(left, top, left, bottom);
  } else if (digit == 1) {
    line(right, top, right, bottom);
  } else if (digit == 2) {
    line(left, top, right, top);
    line(right, top, right, y);
    line(left, y, right, y);
    line(left, y, left, bottom);
    line(left, bottom, right, bottom);
  } else if (digit == 3) {
    line(left, top, right, top);
    line(right, top, right, bottom);
    line(left, y, right, y);
    line(left, bottom, right, bottom);
  } else if (digit == 4) {
    line(left, top, left, y);
    line(left, y, right, y);
    line(right, top, right, bottom);
  } else if (digit == 5) {
    line(left, top, right, top);
    line(left, top, left, y);
    line(left, y, right, y);
    line(right, y, right, bottom);
    line(left, bottom, right, bottom);
  } else if (digit == 6) {
    line(left, top, right, top);
    line(left, top, left, bottom);
    line(left, y, right, y);
    line(left, bottom, right, bottom);
    line(right, y, right, bottom);
  } else if (digit == 7) {
    line(left, top, right, top);
    line(right, top, right, bottom);
  } else if (digit == 8) {
    line(left, top, right, top);
    line(right, top, right, bottom);
    line(left, bottom, right, bottom);
    line(left, top, left, bottom);
    line(left, y, right, y);
  } else {
    line(left, top, right, top);
    line(left, top, left, y);
    line(right, top, right, bottom);
    line(left, y, right, y);
    line(left, bottom, right, bottom);
  }
  strokeCap(ROUND);
}
