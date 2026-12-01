# The one place this app talks to a language model. Everything else in the app
# calls LanguageModel.ask and gets back text, or nil when no answer came.
#
#   LanguageModel.ask("Name a taco filling.")
#   LanguageModel.ask(prompt, { "instructions" => "Answer in one sentence." })
#
# The model's answer is different every time. The code around the call is not:
# which model, how long the answer may be, how long to wait, what happens when
# no answer comes, and what gets written in the log.
class LanguageModel
  MODEL = "claude-haiku-5-5"

  # How long an answer may be, counted in tokens (a token is about four characters).
  # The model's own thinking counts toward this, so it is more than the answer needs.
  MAX_TOKENS = 2000

  # The key is a secret, so it is never in the code: it is read from the
  # environment, which is set apart from the code in every place the app runs.
  # See docs/digest.md.
  def self.set_up?
    ENV["LANGUAGE_MODEL_KEY"].present?
  end

  def self.ask(prompt, options = {})
    instructions = options["instructions"]

    # Tests never call the model: it costs money, it is slow, and its answer
    # changes. A test says what the answer will be, then checks what the app
    # sent (last_request) and what the app did with the answer.
    if Rails.env.test?
      @last_request = { "prompt" => prompt, "instructions" => instructions }
      return @canned_answer
    end

    if !set_up?
      Rails.logger.info("LanguageModel: no LANGUAGE_MODEL_KEY, so nothing was sent.")
      return nil
    end

    request = {
      :model => MODEL,
      :max_tokens => MAX_TOKENS,
      :output_config => { :effort => "low" },
      :messages => [{ :role => "user", :content => prompt }]
    }
    # Instructions travel apart from the prompt, as the app's own voice.
    if instructions.present?
      request[:system_] = [{ :type => "text", :text => instructions }]
    end

    begin
      client = Anthropic::Client.new(api_key: ENV["LANGUAGE_MODEL_KEY"], timeout: 30, max_retries: 1)
      message = client.messages.create(**request)
    rescue Anthropic::Errors::AuthenticationError
      Rails.logger.error("LanguageModel: the API key was refused.")
      return nil
    rescue Anthropic::Errors::RateLimitError
      Rails.logger.error("LanguageModel: too many requests, or the spending limit was reached.")
      return nil
    rescue Anthropic::Errors::APIStatusError => error
      Rails.logger.error("LanguageModel: the API answered #{error.status}.")
      return nil
    rescue Anthropic::Errors::APIConnectionError
      Rails.logger.error("LanguageModel: no answer from the API.")
      return nil
    end

    # Every call is paid for by the token, in and out. The log keeps the count.
    Rails.logger.info("LanguageModel: #{message.usage.input_tokens} tokens in, #{message.usage.output_tokens} tokens out (#{MODEL}).")

    if message.stop_reason == :refusal
      Rails.logger.info("LanguageModel: the model declined to answer.")
      return nil
    end

    # The answer comes back as a list of blocks; the text blocks are the answer.
    answer = ""
    for block in message.content
      if block.type == :text
        answer = answer + block.text
      end
    end
    return answer
  end

  # For tests only.
  def self.canned_answer=(text)
    @canned_answer = text
  end

  def self.last_request
    return @last_request
  end
end
