# Demo data for FacilityFlow. Run with: bin/rails db:seed
# All people and emails are made up.

Message.delete_all
StatusChange.delete_all
MaintenanceRequest.delete_all
User.delete_all
Facility.delete_all

PASSWORD = "password123"

def staff(name, email, role, facility, specialty = nil)
  User.create!(name: name, email: email, password: PASSWORD, role: role,
               specialty: specialty, facility: facility)
end

library = Facility.create!(name: "University Library")
hostel = Facility.create!(name: "Shaw College Hostel")
sports = Facility.create!(name: "Sports Centre")

lily = staff("Lily Chan", "lily@library.example.com", "dispatcher", library)
staff("Ken Wong", "ken@library.example.com", "technician", library, "electrical")
mei = staff("Mei Lin", "mei@library.example.com", "technician", library, "plumbing")
tom = staff("Tom Yip", "tom@library.example.com", "technician", library, "furniture")
staff("Joy Cheung", "joy@library.example.com", "technician", library, "cleaning")
staff("Sam Lau", "sam@library.example.com", "technician", library, "security")

henry = staff("Henry Lau", "henry@hostel.example.com", "dispatcher", hostel)
eric = staff("Eric Ho", "eric@hostel.example.com", "technician", hostel, "electrical")
staff("Grace Tam", "grace@hostel.example.com", "technician", hostel, "plumbing")

staff("Sara Ho", "sara@sports.example.com", "dispatcher", sports)
staff("Leo Chow", "leo@sports.example.com", "technician", sports, "cleaning")

amy = User.create!(name: "Amy Lee", email: "amy@student.example.com", password: PASSWORD, role: "reporter")
ben = User.create!(name: "Ben Ng", email: "ben@student.example.com", password: PASSWORD, role: "reporter")

# Waiting for the dispatcher, with a short conversation
light = amy.reported_requests.create!(facility: library, title: "Flickering ceiling light",
                                      location: "2/F reading room", category: "electrical", priority: "medium",
                                      description: "The light above the long tables keeps flickering.")
light.messages.create!(user: lily, body: "Which table is it exactly?")
light.messages.create!(user: amy, body: "Table 12, next to the window.")

# Assigned to a technician
leak = amy.reported_requests.create!(facility: library, title: "Water leaking from the sink",
                                     location: "G/F washroom", category: "plumbing", priority: "high",
                                     description: "Water drips from under the second sink.")
leak.assign(mei, by: lily)
leak.messages.create!(user: mei, body: "I will check it this afternoon.")

# Resolved
ac = ben.reported_requests.create!(facility: hostel, title: "Air conditioner not cooling",
                                   location: "Room 512", category: "electrical", priority: "high",
                                   description: "The AC is running but only blows warm air.")
ac.assign(eric, by: henry)
ac.resolve("Cleaned the filter and checked the unit. It cools normally now.", by: eric)

# Resolved, then reopened by the student
desk = amy.reported_requests.create!(facility: library, title: "Wobbly desk",
                                     location: "3/F quiet zone", category: "furniture", priority: "low",
                                     description: "One leg of the desk is loose.")
desk.assign(tom, by: lily)
desk.resolve("Tightened the screws.", by: tom)
desk.reopen(by: amy)
desk.messages.create!(user: amy, body: "It is loose again after one day.")

ben.reported_requests.create!(facility: sports, title: "Showers have no hot water",
                              location: "Changing room", category: "plumbing", priority: "high",
                              description: "Showers 3 and 4 only give cold water.")

puts "Seeded #{Facility.count} facilities, #{User.count} users and #{MaintenanceRequest.count} requests."