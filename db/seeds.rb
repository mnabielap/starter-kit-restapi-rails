# frozen_string_literal: true

# This safely creates an Admin user directly in the DB
admin = User.find_or_initialize_by(email: 'admin@example.com')
admin.name = 'Super Admin'
admin.password = 'password123'
admin.role = 'admin'
admin.is_email_verified = true
admin.save!

puts "✅ Admin user (admin@example.com) seeded successfully!"