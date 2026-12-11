# frozen_string_literal: true

require 'spec_helper'

# JRuby and TruffleRuby have no Ractor at all; Ractor#value, which these
# examples rely on, came with Ruby 4.0.
ractor_value = defined?(Ractor) && Ractor.method_defined?(:value)

RSpec.describe 'Ractor compatibility', if: ractor_value do # rubocop:disable RSpec/DescribeClass
  around do |example|
    experimental = Warning[:experimental]
    Warning[:experimental] = false
    translators = RouteTranslator.instance_variable_get(:@translators)
    RouteTranslator.instance_variable_set(:@translators, {})
    example.run
  ensure
    Warning[:experimental] = experimental
    RouteTranslator.instance_variable_set(:@translators, translators)
  end

  it 'reads the version inside a non-main Ractor' do
    version = Ractor.new { RouteTranslator::VERSION::STRING }.value

    expect(version).to match(/\A\d+\.\d+\.\d+/)
  end

  it 'reads a translator inside a non-main Ractor, once made shareable' do
    RouteTranslator.add_translator(:main, locale_param_key: :lang)
    RouteTranslator.make_shareable!
    locale_param_key = Ractor.new { RouteTranslator.translator_for(:main).locale_param_key }.value

    expect(locale_param_key).to eq(:lang)
  end
end
