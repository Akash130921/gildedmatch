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
