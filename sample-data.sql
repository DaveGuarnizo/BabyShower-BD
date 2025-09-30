-- Sample data for Baby Shower Database
-- Updated to match the new schema with roles and invitation tokens
USE babyshower_db;

-- Insert sample users (Parents and Admin)
INSERT INTO users (username, email, password, first_name, last_name, phone, role) VALUES
('johndoe', 'john.doe@email.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', 'John', 'Doe', '+1234567890', 'PARENT'),
('janesmith', 'jane.smith@email.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', 'Jane', 'Smith', '+1234567891', 'PARENT'),
('mikejohnson', 'mike.johnson@email.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', 'Mike', 'Johnson', '+1234567892', 'PARENT');

-- Get user IDs for relationships
DECLARE @john_id UNIQUEIDENTIFIER = (SELECT id FROM users WHERE username = 'johndoe');
DECLARE @jane_id UNIQUEIDENTIFIER = (SELECT id FROM users WHERE username = 'janesmith');
DECLARE @mike_id UNIQUEIDENTIFIER = (SELECT id FROM users WHERE username = 'mikejohnson');

-- Insert sample baby shower events
INSERT INTO events (title, description, event_date, location, host_user_id, baby_gender, baby_name, due_date, status) VALUES
('Welcome Baby Emma!', 'Join us in celebrating the upcoming arrival of baby Emma. Food, games, and fun for everyone!', '2024-02-15 14:00:00', '123 Main St, Party Room, City, State 12345', @jane_id, 'FEMALE', 'Emma', '2024-03-01', 'PUBLISHED'),
('Little Prince Arriving Soon', 'Celebrating our little prince with friends and family. Can''t wait to meet our bundle of joy!', '2024-03-20 15:00:00', '456 Oak Ave, Community Center, City, State 12345', @mike_id, 'MALE', 'Alexander', '2024-04-10', 'PUBLISHED');

-- Get event IDs
DECLARE @emma_event_id UNIQUEIDENTIFIER = (SELECT id FROM events WHERE title = 'Welcome Baby Emma!');
DECLARE @alex_event_id UNIQUEIDENTIFIER = (SELECT id FROM events WHERE title = 'Little Prince Arriving Soon');

-- Insert parents-events relationships
INSERT INTO parents_events (parent_id, event_id, role) VALUES
(@jane_id, @emma_event_id, 'MAMA'),
(@john_id, @emma_event_id, 'PAPA'),
(@mike_id, @alex_event_id, 'PAPA');

-- Insert sample guests with unique invitation tokens
INSERT INTO guests (event_id, name, email, phone, origin, relation, rsvp_status, number_of_guests, dietary_restrictions, invitation_token) VALUES
(@emma_event_id, 'Sarah Wilson', 'sarah.wilson@email.com', '+1234567893', 'MAMA', 'family', 'CONFIRMED', 2, NULL, 'token_emma_sarah_1234567890abcdef'),
(@emma_event_id, 'Tom Brown', 'tom.brown@email.com', '+1234567894', 'PAPA', 'friend', 'DECLINED', 0, NULL, 'token_emma_tom_abcdef1234567890'),
(@emma_event_id, 'Lisa Davis', 'lisa.davis@email.com', '+1234567895', 'MAMA', 'work', 'PENDING', 1, 'Vegetarian', 'token_emma_lisa_567890abcdef1234'),
(@alex_event_id, 'Robert Taylor', 'robert.taylor@email.com', '+1234567896', 'PAPA', 'family', 'CONFIRMED', 1, NULL, 'token_alex_robert_7890abcdef123456'),
(@alex_event_id, 'Maria Garcia', 'maria.garcia@email.com', '+1234567897', 'PAPA', 'friend', 'CONFIRMED', 2, 'Gluten-free', 'token_alex_maria_abcdef5678901234');

-- Get guest IDs
DECLARE @sarah_guest_id UNIQUEIDENTIFIER = (SELECT id FROM guests WHERE invitation_token = 'token_emma_sarah_1234567890abcdef');
DECLARE @tom_guest_id UNIQUEIDENTIFIER = (SELECT id FROM guests WHERE invitation_token = 'token_emma_tom_abcdef1234567890');
DECLARE @lisa_guest_id UNIQUEIDENTIFIER = (SELECT id FROM guests WHERE invitation_token = 'token_emma_lisa_567890abcdef1234');
DECLARE @robert_guest_id UNIQUEIDENTIFIER = (SELECT id FROM guests WHERE invitation_token = 'token_alex_robert_7890abcdef123456');
DECLARE @maria_guest_id UNIQUEIDENTIFIER = (SELECT id FROM guests WHERE invitation_token = 'token_alex_maria_abcdef5678901234');

-- Insert sample gift items with reservation system
INSERT INTO gifts (event_id, name, description, category, price, store_name, store_url, qty_total, qty_reserved, priority) VALUES
(@emma_event_id, 'Baby Onesies Set', 'Pack of 5 cute baby onesies in various colors', 'CLOTHING', 25.99, 'Baby Store', 'https://babystore.com/onesies', 3, 1, 3),
(@emma_event_id, 'Wooden Baby Blocks', 'Educational wooden blocks with letters and numbers', 'TOYS', 19.99, 'Toy World', 'https://toyworld.com/blocks', 2, 1, 4),
(@emma_event_id, 'Baby Rocking Chair', 'Comfortable rocking chair for baby''s room', 'FURNITURE', 89.99, 'Furniture Plus', 'https://furnitureplus.com/rocking-chair', 1, 0, 5),
(@emma_event_id, 'Baby Books Collection', 'Set of 10 classic baby books', 'BOOKS', 35.00, 'Book Store', 'https://bookstore.com/baby-books', 2, 1, 2),
(@alex_event_id, 'Baby Car Seat', 'Safe and comfortable car seat for newborns', 'OTHER', 159.99, 'Safety First', 'https://safetyfirst.com/car-seat', 1, 0, 5),
(@alex_event_id, 'Baby Stroller', 'Lightweight stroller perfect for daily walks', 'OTHER', 199.99, 'Baby Gear', 'https://babygear.com/stroller', 1, 1, 5);

-- Get gift IDs
DECLARE @onesies_gift_id UNIQUEIDENTIFIER = (SELECT id FROM gifts WHERE name = 'Baby Onesies Set' AND event_id = @emma_event_id);
DECLARE @blocks_gift_id UNIQUEIDENTIFIER = (SELECT id FROM gifts WHERE name = 'Wooden Baby Blocks' AND event_id = @emma_event_id);
DECLARE @books_gift_id UNIQUEIDENTIFIER = (SELECT id FROM gifts WHERE name = 'Baby Books Collection' AND event_id = @emma_event_id);
DECLARE @stroller_gift_id UNIQUEIDENTIFIER = (SELECT id FROM gifts WHERE name = 'Baby Stroller' AND event_id = @alex_event_id);

-- Insert gift reservations
INSERT INTO gift_reservations (gift_id, guest_id, quantity, notes) VALUES
(@onesies_gift_id, @sarah_guest_id, 1, 'Size 0-3 months'),
(@blocks_gift_id, @lisa_guest_id, 1, 'Educational toy for development'),
(@books_gift_id, @sarah_guest_id, 1, 'Bedtime stories collection'),
(@stroller_gift_id, @maria_guest_id, 1, 'Travel system with car seat');

-- Insert sample messages
INSERT INTO messages (event_id, guest_id, guest_name, message_text, is_anonymous) VALUES
(@emma_event_id, @sarah_guest_id, NULL, 'Congratulations on your upcoming bundle of joy! Emma is going to be so loved. Can''t wait to meet her!', 0),
(@emma_event_id, NULL, 'Anonymous', 'Wishing you all the best for your new arrival! May Emma bring you endless joy and happiness.', 1),
(@alex_event_id, @robert_guest_id, NULL, 'Congratulations on your little prince! Alexander is such a strong name. Best wishes!', 0),
(@alex_event_id, NULL, 'Family Friend', 'Can''t wait to spoil little Alexander! He''s going to be so handsome like his parents.', 1);

-- Insert invitation logs to track guest interactions
INSERT INTO invitation_logs (guest_id, action, ip_address, user_agent) VALUES
(@sarah_guest_id, 'SENT', '192.168.1.100', 'Email Client'),
(@sarah_guest_id, 'OPENED', '192.168.1.101', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'),
(@sarah_guest_id, 'RSVP_CONFIRMED', '192.168.1.101', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'),
(@sarah_guest_id, 'GIFT_RESERVED', '192.168.1.101', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'),
(@tom_guest_id, 'SENT', '192.168.1.100', 'Email Client'),
(@tom_guest_id, 'OPENED', '192.168.1.102', 'Mozilla/5.0 (iPhone; CPU iPhone OS 14_0 like Mac OS X)'),
(@tom_guest_id, 'RSVP_DECLINED', '192.168.1.102', 'Mozilla/5.0 (iPhone; CPU iPhone OS 14_0 like Mac OS X)'),
(@lisa_guest_id, 'SENT', '192.168.1.100', 'Email Client'),
(@lisa_guest_id, 'OPENED', '192.168.1.103', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36'),
(@robert_guest_id, 'SENT', '192.168.1.100', 'Email Client'),
(@robert_guest_id, 'OPENED', '192.168.1.104', 'Mozilla/5.0 (Android 11; Mobile; rv:68.0) Gecko/68.0'),
(@robert_guest_id, 'RSVP_CONFIRMED', '192.168.1.104', 'Mozilla/5.0 (Android 11; Mobile; rv:68.0) Gecko/68.0'),
(@maria_guest_id, 'SENT', '192.168.1.100', 'Email Client'),
(@maria_guest_id, 'OPENED', '192.168.1.105', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:91.0) Gecko/20100101 Firefox/91.0'),
(@maria_guest_id, 'RSVP_CONFIRMED', '192.168.1.105', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:91.0) Gecko/20100101 Firefox/91.0'),
(@maria_guest_id, 'GIFT_RESERVED', '192.168.1.105', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:91.0) Gecko/20100101 Firefox/91.0');

-- Note: Photos would typically be uploaded through the application interface
-- This is just a placeholder for the structure
-- INSERT INTO photos (event_id, user_id, filename, original_filename, file_path, file_size, mime_type, description) VALUES
-- (@emma_event_id, @jane_id, 'baby_shower_1.jpg', 'baby_shower_photo_1.jpg', '/uploads/photos/baby_shower_1.jpg', 1024000, 'image/jpeg', 'Group photo at the baby shower');