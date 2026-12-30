local quotes = {
  -- 25 philosophical quotes on hard work, depth, and discipline
  "We are what we repeatedly do. Excellence, then, is not an act, but a habit. -Aristotle",
  "The whole future lies in uncertainty: live immediately. -Seneca",
  "Luck is what happens when preparation meets opportunity. -Seneca",
  "It is the power of the mind to be unconquerable. -Seneca",
  "No man is free who is not master of himself. -Epictetus",
  "First say to yourself what you would be, then do what you have to do. -Epictetus",
  "Waste no more time arguing about what a good man should be. Be one. -Marcus Aurelius",
  "You have power over your mind, not outside events. -Marcus Aurelius",
  "The impediment to action advances action. What stands in the way becomes the way. -Marcus Aurelius",
  "He who has a why to live can bear almost any how. -Friedrich Nietzsche",
  "That which does not kill us makes us stronger. -Friedrich Nietzsche",
  "To live is to suffer, to survive is to find meaning in the suffering. -Friedrich Nietzsche",
  "Simplicity, simplicity, simplicity. -Henry David Thoreau",
  "It is not enough to be busy. The question is: what are we busy about? -Henry David Thoreau",
  "Nothing great was ever achieved without enthusiasm. -Ralph Waldo Emerson",
  "Do not go where the path may lead, go instead where there is no path. -Ralph Waldo Emerson",
  "The struggle itself toward the heights is enough to fill a man's heart. -Albert Camus",
  "It does not matter how slowly you go as long as you do not stop. -Confucius",
  "The man who moves a mountain begins by carrying away small stones. -Confucius",
  "The journey of a thousand miles begins with a single step. -Lao Tzu",
  "Great things are done by a series of small things brought together. -Vincent van Gogh",
  "Give me six hours to chop down a tree and I will spend the first four sharpening the axe. -Abraham Lincoln",
  "Continuous effort, not strength or intelligence, is the key to unlocking our potential. -Winston Churchill",
  "Man is the measure of all things. -Protagoras",
  "The unexamined life is not worth living. -Socrates",

  -- 75 modern quotes on hard work, discipline, and depth
  "Discipline equals freedom. -Jocko Willink",
  "The only easy day was yesterday. -Jocko Willink",
  "Good. -Jocko Willink",
  "Motivation is garbage. Motivation comes and goes. -David Goggins",
  "You are in danger of living a life so comfortable and soft that you will die without ever realizing your true potential. -David Goggins",
  "Suffering is the true test of life. -David Goggins",
  "Most people don't even know what their soul, their inner-self, looks like because they're afraid to look at it. -David Goggins",
  "Nobody cares, work harder. -David Goggins",
  "When you think you're done, you're only 40% into what your body's capable of doing. -David Goggins",
  "Callous your mind through pain and suffering. -David Goggins",
  "The most important conversations you'll ever have are the ones you'll have with yourself. -David Goggins",
  "Sleep is a foundational pillar of mental and physical health. -Andrew Huberman",
  "Discipline is the pathway to freedom, but you have to build the systems that make discipline automatic. -Andrew Huberman",
  "Dopamine is the molecule of motivation, and how you manage it determines how far you'll go. -Andrew Huberman",
  "The best tool you have for behavioral change is consistency, not intensity. -Andrew Huberman",
  "Deliberate cold exposure and hard work both teach the mind to stay calm under stress. -Andrew Huberman",
  "Get sunlight in your eyes within the first hour of waking to anchor your whole day. -Andrew Huberman",
  "Hard things will teach you lessons that ease and comfort never will. -Andrew Huberman",
  "I've failed over and over and over again in my life, and that is why I succeed. -Michael Jordan",
  "I can accept failure, everyone fails at something. But I can't accept not trying. -Michael Jordan",
  "Talent wins games, but teamwork and intelligence win championships. -Michael Jordan",
  "The moment you give up is the moment you let someone else win. -Kobe Bryant",
  "Great things come from hard work and perseverance. No excuses. -Kobe Bryant",
  "If you're afraid to fail, then you're probably going to fail. -Kobe Bryant",
  "I have nothing in common with lazy people who blame others for their lack of success. -Kobe Bryant",
  "Rest at the end, not in the middle. -Kobe Bryant",
  "There is no gain without pain. -Arnold Schwarzenegger",
  "The mind is the limit. As long as the mind can envision the fact that you can do something, you can do it. -Arnold Schwarzenegger",
  "Strength does not come from winning. Your struggles develop your strengths. -Arnold Schwarzenegger",
  "Nobody who ever gave his best regretted it. -George Halas",
  "Hard work beats talent when talent doesn't work hard. -Tim Notke",
  "Blood, sweat, and respect. First two you give, last one you earn. -Dwayne Johnson",
  "Success isn't always about greatness. It's about consistency. Consistent hard work leads to success. -Dwayne Johnson",
  "If you always put limits on everything you do, physical or anything else, it will spread into your work and into your life. -Bruce Lee",
  "I fear not the man who has practiced 10,000 kicks once, but the man who has practiced one kick 10,000 times. -Bruce Lee",
  "Do not pray for an easy life, pray for the strength to endure a difficult one. -Bruce Lee",
  "Absorb what is useful, discard what is not, add what is uniquely your own. -Bruce Lee",
  "Champions keep playing until they get it right. -Billie Jean King",
  "I hated every minute of training, but I said, don't quit. Suffer now and live the rest of your life as a champion. -Muhammad Ali",
  "It isn't the mountains ahead to climb that wear you out; it's the pebble in your shoe. -Muhammad Ali",
  "Champions aren't made in gyms. Champions are made from something they have deep inside them: a desire, a dream, a vision. -Muhammad Ali",
  "The fight is won or lost far away from witnesses, behind the lines, in the gym, and out there on the road. -Muhammad Ali",
  "Somewhere behind the athlete you've become and the hours of practice and the coaches who have pushed you is a little girl who fell in love with the game. -Mia Hamm",
  "It doesn't matter how strong your opponents are; if you give everything, you have nothing to fear. -Michael Phelps",
  "You can't put a limit on anything. The more you dream, the farther you get. -Michael Phelps",
  "I don't focus on what I'm up against. I focus on my goals and I try to ignore the rest. -Venus Williams",
  "The vision must be followed by the venture. It is not enough to stare up the steps, we must step up the stairs. -Vince Lombardi",
  "The price of success is hard work, dedication to the job at hand, and the determination that whether we win or lose, we have applied the best of ourselves. -Vince Lombardi",
  "Winning isn't everything, but wanting to win is. -Vince Lombardi",
  "Pain is temporary. It may last a minute, or an hour, or a day, or a year, but eventually it will subside. -Lance Armstrong",
  "Hard work spotlights the character of people: some turn up their sleeves, some turn up their noses, and some don't turn up at all. -Sam Ewing",
  "Success is not the key to happiness. Happiness is the key to success. If you love what you are doing, you will be successful. -Albert Schweitzer",
  "I'm a greater believer in luck, and I find the harder I work the more I have of it. -Thomas Jefferson",
  "Genius is one percent inspiration and ninety-nine percent perspiration. -Thomas Edison",
  "I have not failed. I've just found 10,000 ways that won't work. -Thomas Edison",
  "Stay hungry, stay foolish. -Steve Jobs",
  "Your work is going to fill a large part of your life, and the only way to be truly satisfied is to do what you believe is great work. -Steve Jobs",
  "I'm convinced that about half of what separates successful entrepreneurs from the non-successful ones is pure perseverance. -Steve Jobs",
  "If you get up one more time than you fall, you will make it through. -Christopher Reeve",
  "When you want to succeed as bad as you want to breathe, then you'll be successful. -Eric Thomas",
  "You didn't come this far to only come this far. -Eric Thomas",
  "Amateurs sit and wait for inspiration, the rest of us just get up and go to work. -Stephen King",
  "You can't build a reputation on what you are going to do. -Henry Ford",
  "Whether you think you can or you think you can't, you're right. -Henry Ford",
  "The only place where success comes before work is in the dictionary. -Vidal Sassoon",
  "Push yourself, because no one else is going to do it for you. -Unknown, popularized by fitness culture",
  "The pain of discipline is far less than the pain of regret. -Unknown, popularized by fitness culture",
  "You don't have to be great to start, but you have to start to be great. -Zig Ziglar",
  "Sweat is just fat crying. -Unknown, popularized by fitness culture",
  "It's going to be a journey. It's not a sprint to get in shape. -Kerri Walsh Jennings",
  "I've never viewed myself as a runner. I view myself as someone who chases something greater. -Eliud Kipchoge",
  "No human is limited. -Eliud Kipchoge",
  "Pain is inevitable. Suffering is optional. -Haruki Murakami",
  "You have to be at your strongest mentally to overcome the negative energy that you're going to face. -Kevin Durant",
  "Work like there is someone working twenty-four hours a day to take it away from you. -Mark Cuban",
  "Focus on the journey, not the destination. Joy is found not in finishing an activity but in doing it. -Greg Anderson",
  "There is no substitute for hard work. -Thomas Edison",
  "The difference between the impossible and the possible lies in a person's determination. -Tommy Lasorda",
  "You are never too old to set another goal or to dream a new dream. -C.S. Lewis",
  "It always seems impossible until it's done. -Nelson Mandela",
  "The greatest glory in living lies not in never falling, but in rising every time we fall. -Nelson Mandela",
}

math.randomseed(os.time())
local quote = quotes[math.random(#quotes)]

-- Word-wrap the quote so it doesn't span the whole screen, and put the
-- author on its own line underneath.
local QUOTE_WIDTH = 60

local function wrap(text, width)
  local out, line = {}, ""
  for word in text:gmatch("%S+") do
    if line == "" then
      line = word
    elseif #line + 1 + #word <= width then
      line = line .. " " .. word
    else
      table.insert(out, line)
      line = word
    end
  end
  if line ~= "" then
    table.insert(out, line)
  end
  return out
end

local body, author = quote:match("^(.*) %-(.*)$")
local quote_lines = wrap(body or quote, QUOTE_WIDTH)
if author then
  table.insert(quote_lines, "— " .. author)
end

-- One centered section per line, placed under the keys.
local quote_sections = {}
for _, line in ipairs(quote_lines) do
  table.insert(quote_sections, {
    text = { line, hl = "SnacksDashboardDesc" },
    align = "center",
  })
end

-- How many lines to raise just the logo. The extra gap under the logo pushes
-- the menu down, and the matching space under the quote cancels that out,
-- so only the logo moves.
local LOGO_LIFT = 2

-- user@host, shown on its own line halfway between the logo and the menu.
local user_host = vim.uv.os_get_passwd().username .. "@" .. vim.fn.hostname()
quote_sections[#quote_sections].padding = LOGO_LIFT

-- Neovim logo, drawn two-tone like fastfetch: everything left of
-- LOGO_SPLIT (left stem + diagonal) is blue, the right stem is green.
local logo = {
  [[     .          .     ]],
  [[   ';;,.        ::'   ]],
  [[ ,:::;,,        :ccc, ]],
  [[,::c::,,,,.     :cccc,]],
  [[,cccc:;;;;;.    cllll,]],
  [[,cccc;.;;;;;,   cllll;]],
  [[:cccc; .;;;;;;. coooo;]],
  [[;llll;   ,:::::'loooo;]],
  [[;llll:    ':::::loooo:]],
  [[:oooo:     .::::llodd:]],
  [[.;ooo:       ;cclooo:.]],
  [[  .;oc        'coo;.  ]],
  [[    .'         .,.    ]],
}
local LOGO_SPLIT = 16

local function set_logo_hl()
  vim.api.nvim_set_hl(0, "DashboardLogoLeft", { fg = "#c4b28a" }) -- kanagawa dragonYellow (sand)
  vim.api.nvim_set_hl(0, "DashboardLogoRight", { fg = "#c4746e" }) -- kanagawa dragonRed (salmon)
end
set_logo_hl()
-- Colorschemes clear custom highlights when they load, so re-apply after.
vim.api.nvim_create_autocmd("ColorScheme", { callback = set_logo_hl })

local logo_sections = {}
for _, line in ipairs(logo) do
  table.insert(logo_sections, {
    text = {
      { line:sub(1, LOGO_SPLIT), hl = "DashboardLogoLeft" },
      { line:sub(LOGO_SPLIT + 1), hl = "DashboardLogoRight" },
    },
    align = "center",
  })
end
logo_sections[#logo_sections].padding = LOGO_LIFT

local dashboard_items = {
  { key = "f", desc = "Find File", action = ":lua Snacks.picker.files()" },
  { key = "n", desc = "New File", action = ":ene | startinsert" },
  { key = "g", desc = "Find Text", action = ":lua Snacks.picker.grep()" },
  { key = "r", desc = "Recent Files", action = ":lua Snacks.picker.recent()" },
  { key = "c", desc = "Config", action = ":lua Snacks.picker.files({cwd = vim.fn.stdpath('config')})" },
  { key = "s", desc = "Restore Session", action = ":lua require('persistence').load()" },
  { key = "l", desc = "Lazy", action = ":Lazy" },
  { key = "q", desc = "Quit", action = ":qa" },
}

-- Find the longest description so every line pads out to the same total
-- width, keeping the [key] column aligned and the whole block symmetrical.
local max_desc = 0
for _, item in ipairs(dashboard_items) do
  max_desc = math.max(max_desc, #item.desc)
end

local dashboard_keys = {}
for _, item in ipairs(dashboard_items) do
  local pad = string.rep(" ", max_desc - #item.desc + 10)
  table.insert(dashboard_keys, {
    key = item.key,
    action = item.action,
    text = {
      { item.desc, hl = "SnacksDashboardDesc" },
      { pad, hl = "SnacksDashboardDesc" },
      { "[" .. item.key .. "]", hl = "SnacksDashboardKey" },
    },
  })
end

return {
  { "folke/noice.nvim", enabled = false },
  { "MunifTanjim/nui.nvim", enabled = false },
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = {
        enabled = true,
        preset = {
          keys = dashboard_keys,
        },
        sections = vim.list_extend(
          vim.list_extend(logo_sections, {
            { text = { user_host, hl = "SnacksDashboardDesc" }, align = "center", padding = LOGO_LIFT },
            { section = "keys", gap = 0, padding = 1, align = "center" },
          }),
          quote_sections
        ),
      },
    },
  },
}
