module NavigationHelpers
  def path_to(page_name)
    case page_name
    when /^the login page$/
      login_path
    when /^the requests page$/
      maintenance_requests_path
    when /^the new request page$/
      new_maintenance_request_path
    when /^the page for "(.*)"$/
      maintenance_request_path(MaintenanceRequest.find_by!(title: $1))
    else
      raise "Can't find mapping from \"#{page_name}\" to a path."
    end
  end
end

World(NavigationHelpers)