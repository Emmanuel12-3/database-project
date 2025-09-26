-- 1) Create database and select it
CREATE DATABASE
  USE DATABASE

-- 2) Authors table (stores authors)
CREATE TABLE authors (
  author_id   INT AUTO_INCREMENT PRIMARY KEY,
  full_name   VARCHAR(150) NOT NULL,
  bio         TEXT,
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 3) Categories table (one-to-many with books)
CREATE TABLE categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(100) NOT NULL UNIQUE,
  description VARCHAR(255)
) ENGINE=InnoDB;

-- 4) Books table
CREATE TABLE books (
  book_id         INT AUTO_INCREMENT PRIMARY KEY,
  title           VARCHAR(255) NOT NULL,
  isbn            VARCHAR(20) UNIQUE,
  category_id     INT,
  published_year  SMALLINT,
  copies_total    INT NOT NULL DEFAULT 1,
  copies_available INT NOT NULL DEFAULT 1,
  created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_copies_nonnegative CHECK (copies_total >= 0 AND copies_available >= 0),
  CONSTRAINT fk_books_category FOREIGN KEY (category_id) REFERENCES categories(category_id)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 5) Many-to-Many join table between books and authors
CREATE TABLE book_authors (
  book_id   INT NOT NULL,
  author_id INT NOT NULL,
  role      VARCHAR(80), -- e.g., "Author", "Editor", "Illustrator"
  PRIMARY KEY (book_id, author_id),
  CONSTRAINT fk_ba_book FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_ba_author FOREIGN KEY (author_id) REFERENCES authors(author_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 6) Members table (library users)
CREATE TABLE members (
  member_id  INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name  VARCHAR(100) NOT NULL,
  email      VARCHAR(150) UNIQUE,
  phone      VARCHAR(30),
  join_date  DATE DEFAULT CURRENT_DATE,
  status     ENUM('active','suspended','closed') DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 7) One-to-one: Member cards
-- We model this as member_cards.member_id being both PRIMARY KEY and FOREIGN KEY -> members.member_id
CREATE TABLE member_cards (
  member_id   INT NOT NULL PRIMARY KEY,      -- enforces 1:1: each card belongs to exactly one member,
  card_number VARCHAR(50) NOT NULL UNIQUE,   -- unique card identifier
  issued_date DATE NOT NULL DEFAULT CURRENT_DATE,
  expiry_date DATE,
  CONSTRAINT fk_card_member FOREIGN KEY (member_id) REFERENCES members(member_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 8) Loans table (records borrowing events)
CREATE TABLE loans (
  loan_id      INT AUTO_INCREMENT PRIMARY KEY,
  book_id      INT NOT NULL,
  member_id    INT NOT NULL,
  loan_date    DATE NOT NULL DEFAULT CURRENT_DATE,
  due_date     DATE NOT NULL,
  return_date  DATE,
  status       ENUM('on_loan','returned','overdue') NOT NULL DEFAULT 'on_loan',
  CONSTRAINT fk_loans_book FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_loans_member FOREIGN KEY (member_id) REFERENCES members(member_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  INDEX idx_loans_book (book_id),
  INDEX idx_loans_member (member_id)
) ENGINE=InnoDB;

-- 9) Optional: A simple staff table (one staff per member optional relationship not enforced here)
CREATE TABLE staff (
  staff_id   INT AUTO_INCREMENT PRIMARY KEY,
  username   VARCHAR(80) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name  VARCHAR(150),
  role       ENUM('librarian','admin') DEFAULT 'librarian',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 10) Helpful sample data (uncomment to insert example rows)
-- INSERT INTO categories (name, description) VALUES ('Fiction','Fictional works'), ('Science','Science & Technology'), ('Children','Kids books');
-- INSERT INTO authors (full_name) VALUES ('Jane Austen'), ('Isaac Newton'), ('Dr. Seuss');
-- INSERT INTO books (title, isbn, category_id, published_year, copies_total, copies_available) VALUES
--   ('Pride and Prejudice','1111111111', 1, 1813, 3, 3),
--   ('Principia Mathematica','2222222222', 2, 1687, 2, 2),
--   ('The Cat in the Hat','3333333333', 3, 1957, 4, 4);
-- INSERT INTO book_authors (book_id, author_id, role) VALUES (1,1,'Author'), (2,2,'Author'), (3,3,'Author');
-- INSERT INTO members (first_name,last_name,email,phone) VALUES ('Amina','Okoye','amina@example.com','+234801234567'), ('John','Doe','john@example.com','+234809876543');
-- INSERT INTO member_cards (member_id, card_number, expiry_date) VALUES (1,'CARD-0001','2028-12-31'), (2,'CARD-0002','2026-12-31');

-- 11) Example: a view that shows current loans with member and book info
CREATE OR REPLACE VIEW current_loans AS
SELECT l.loan_id, l.book_id, b.title AS book_title, l.member_id,
       CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       l.loan_date, l.due_date, l.return_date, l.status
FROM loans l
JOIN books b ON l.book_id = b.book_id
JOIN members m ON l.member_id = m.member_id
WHERE l.status <> 'returned';

-- End of schema
