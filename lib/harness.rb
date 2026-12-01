# Shared by bin/build and bin/review: the plain Ruby around the agent.
#
# The agent's work is different every run. Everything in this file is the same
# every run: which commands are allowed to start it, how its prompt is put
# together, and how the tests are run and read.
require "json"
require "open3"

module Harness
  ROOT = File.expand_path("..", __dir__)

  # How each agent CLI is started with a prompt and no conversation. An agent
  # that builds may edit files; an agent that reviews is asked not to, and
  # bin/review checks afterwards that it didn't.
  AGENTS = {
    "claude" => {
      "name" => "Claude Code",
      "build" => ["claude", "-p", :prompt, "--permission-mode", "acceptEdits"],
      "review" => ["claude", "-p", :prompt]
    },
    "codex" => {
      "name" => "Codex",
      "build" => ["codex", "exec", :prompt],
      "review" => ["codex", "exec", :prompt]
    },
    "agy" => {
      "name" => "Antigravity CLI",
      "build" => ["agy", "-p", :prompt, "--mode", "accept-edits"],
      "review" => ["agy", "-p", :prompt]
    },
    "gemini" => {
      "name" => "Gemini CLI",
      "build" => ["gemini", "-p", :prompt, "--approval-mode", "auto_edit"],
      "review" => ["gemini", "-p", :prompt]
    }
  }

  def self.stop(message)
    warn(message)
    exit(1)
  end

  # Runs a command and returns what it printed and whether it succeeded.
  def self.run(*command)
    output, status = Open3.capture2e(*command, { :chdir => ROOT })
    return output, status.success?
  end

  # Runs a command that has to work; stops the script if it doesn't.
  def self.run!(*command)
    output, worked = run(*command)
    if !worked
      stop("This command failed: #{command.join(" ")}\n#{output}")
    end
    return output
  end

  # Which agent to use: the AGENT variable, or the choice saved in tmp/agent,
  # or a question the first time.
  def self.agent
    saved = File.join(ROOT, "tmp", "agent")
    choice = ENV["AGENT"]
    if choice.nil? && File.exist?(saved)
      choice = File.read(saved).strip
    end
    if choice.nil?
      print("Which agent do you use? (#{AGENTS.keys.join(", ")}): ")
      choice = $stdin.gets.to_s.strip
      if AGENTS[choice]
        File.write(saved, choice + "\n")
      end
    end
    if AGENTS[choice].nil?
      stop("I don't know the agent \"#{choice}\". Choose one of: #{AGENTS.keys.join(", ")}.")
    end
    program = AGENTS[choice]["build"][0]
    if !system("command -v #{program} > /dev/null 2>&1")
      stop("The #{program} command isn't installed here.")
    end
    return choice
  end

  # Starts the agent with a prompt, shows its work as it goes, and returns
  # everything it printed. Each call is a new process, so the agent starts with
  # no memory of any earlier call.
  def self.ask_agent(choice, mode, prompt)
    command = AGENTS[choice][mode].map { |part| part == :prompt ? prompt : part }
    printed = ""
    Open3.popen2e(*command, { :chdir => ROOT }) do |input, output, thread|
      input.close
      output.each_line do |line|
        print(line)
        printed = printed + line
      end
      if !thread.value.success?
        stop("#{AGENTS[choice]["name"]} stopped with an error. If it has never run in this folder, start it once by hand (#{command[0]}), log in, and try again.")
      end
    end
    return printed
  end

  # Fills a prompt file's {{blanks}}. The prompts are files in prompts/, so
  # changing what the agent is told is an edit anyone can read in a diff.
  def self.prompt(name, blanks)
    text = File.read(File.join(ROOT, "prompts", name + ".md"))
    for blank, value in blanks
      text = text.gsub("{{" + blank + "}}", value.to_s)
    end
    return text
  end

  # Runs the tests. Returns whether they passed, the summary line
  # ("12 runs, 30 assertions, 0 failures, 0 errors, 0 skips"), and the output.
  def self.tests
    output, worked = run("bin/rails", "test")
    summary = output.lines.reverse.find { |line| line.match?(/\d+ runs, \d+ assertions/) }
    if summary.nil?
      summary = "The tests did not run."
      worked = false
    end
    return worked, summary.strip, output
  end

  def self.check_github
    if !system("gh auth status > /dev/null 2>&1")
      stop("The gh command isn't signed in to GitHub here.")
    end
  end

  def self.check_clean
    changes, worked = run("git", "status", "--porcelain")
    if changes.strip != ""
      stop("There are uncommitted changes. Commit them or put them aside first:\n#{changes}")
    end
  end
end
